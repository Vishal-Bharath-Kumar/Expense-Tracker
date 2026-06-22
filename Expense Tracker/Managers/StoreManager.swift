//
//  StoreManager.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import Foundation
import CouchbaseLiteSwift

extension Notification.Name {
    static let syncCompleted = Notification.Name("syncCompleted")
    static let databaseChanged = Notification.Name("databaseChanged")
}

final class StorageManager {

    static let shared = StorageManager()

    private let database: Database
    private let databaseName = "ExpenseTracker"
    private let collectionName = "expenses"
    private var replicator: Replicator?
    private var collectionListenerToken: ListenerToken?
    private let dbQueue = DispatchQueue(label: "com.expensetracker.database")

    private init() {
        do {
            // Load prebuilt database on first launch
            StorageManager.loadPrebuiltDatabaseIfNeeded(name: "ExpenseTracker")

            database = try Database(name: databaseName)
            print("Database path: \(database.path ?? "unknown")")
            // Ensure the expenses collection exists
            let collection = try database.createCollection(name: collectionName)

            collectionListenerToken = collection.addChangeListener { change in
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .databaseChanged, object: nil)
                }
            }
        } catch {
            fatalError("Failed to open Couchbase Lite database: \(error)")
        }
    }

    // MARK: - Prebuilt Database

    /// Copies the bundled prebuilt database on first launch.
    /// The prebuilt `.cblite2` folder must be added to the app bundle as a folder reference.
    private static func loadPrebuiltDatabaseIfNeeded(name: String) {
        guard !Database.exists(withName: name) else {
            print("Database already exists, skipping prebuilt load")
            return
        }

        guard let prebuiltPath = Bundle.main.path(forResource: name, ofType: "cblite2") else {
            print("No prebuilt database found in bundle")
            return
        }

        do {
            try Database.copy(fromPath: prebuiltPath, toDatabase: name, withConfig: nil)
            print("Prebuilt database loaded successfully")
        } catch {
            print("Failed to load prebuilt database: \(error)")
        }
    }

    private func expensesCollection() throws -> Collection {
        guard let collection = try database.collection(name: collectionName) else {
            throw NSError(domain: "StorageManager", code: 1, userInfo: [NSLocalizedDescriptionKey: "Collection '\(collectionName)' not found"])
        }
        return collection
    }

    // MARK: - Capella App Services Sync

    /// Call this after app launch to start syncing with Couchbase Capella.
    /// - Parameters:
    ///   - endpointURL: Your Capella App Services endpoint
    ///   - username: App Services user credentials
    ///   - password: App Services user password
    func startSync(
        endpointURL: String,
        username: String,
        password: String
    ) {
        guard let url = URL(string: endpointURL) else {
            print("Invalid Capella endpoint URL")
            return
        }

        let target = URLEndpoint(url: url)

        // Get expenses collection for replication config
        guard let collection = try? database.collection(name: collectionName) else {
            print("Failed to get expenses collection")
            return
        }

        var collConfig = CollectionConfiguration(collection: collection)
        collConfig.channels = ["user"]

        var config = ReplicatorConfiguration(collections: [collConfig], target: target)
        config.replicatorType = .pushAndPull
        config.continuous = true
        config.authenticator = BasicAuthenticator(
            username: username,
            password: password
        )

        replicator = Replicator(config: config)

        // Listen for pulled deletions (TTL-expired docs) and purge locally
        replicator?.addDocumentReplicationListener { replication in
            if !replication.isPush {
                for doc in replication.documents {
                    if doc.flags.contains(.deleted) || doc.flags.contains(.accessRemoved) {
                        // Purge the local tombstone so it doesn't try to push back
                        try? collection.purge(id: doc.id)
                    }
                }
            }
        }

        // Observe replication status
        replicator?.addChangeListener { change in
            if let error = change.status.error {
                print("Sync Error:", error.localizedDescription)
            }
            print("Sync Status:", change.status.activity)

            if change.status.activity == .idle {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .syncCompleted, object: nil)
                }
            }
        }

        replicator?.start(reset: false)
    }

    func stopSync() {
        replicator?.stop()
    }


    // MARK: - CRUD Operations

    func saveExpense(_ expense: Expense) {
        dbQueue.sync {
            do {
                let collection = try expensesCollection()
                let doc = createDocument(from: expense)
                try collection.save(document: doc)
            } catch {
                print("Save Error:", error)
            }
        }
    }

    func deleteExpense(_ expense: Expense) {
        dbQueue.sync {
            do {
                let collection = try expensesCollection()
                if let doc = try collection.document(id: expense.id.uuidString) {
                    try collection.delete(document: doc)
                }
            } catch {
                print("Delete Error:", error)
            }
        }
    }

    func save(_ expenses: [Expense]) {
        dbQueue.sync {
            do {
                let collection = try expensesCollection()

                // Build set of incoming expense IDs
                let incomingIds = Set(expenses.map { $0.id.uuidString })

                // Collect existing doc IDs
                let query = try database.createQuery(
                    "SELECT META().id FROM \(collectionName) WHERE type = 'expense'"
                )
                let results = try query.execute()
                var existingIds: [String] = []
                for result in results {
                    if let docId = result.string(at: 0) {
                        existingIds.append(docId)
                    }
                }

                // Purge documents not in the incoming set (purge does not replicate)
                for docId in existingIds where !incomingIds.contains(docId) {
                    if let doc = try? collection.document(id: docId) {
                        try collection.purge(document: doc)
                    }
                }

                // Upsert all expenses
                for expense in expenses {
                    let docId = expense.id.uuidString
                    if let existing = try? collection.document(id: docId) {
                        let mutableDoc = existing.toMutable()
                        mutableDoc.setString(expense.title, forKey: "title")
                        mutableDoc.setDouble(expense.amount, forKey: "amount")
                        mutableDoc.setString(expense.category.rawValue, forKey: "category")
                        mutableDoc.setDate(expense.date, forKey: "date")
                        mutableDoc.setString(expense.notes, forKey: "notes")
                        try collection.save(document: mutableDoc)
                    } else {
                        let doc = createDocument(from: expense)
                        try collection.save(document: doc)
                    }
                }

            } catch {
                print("Saving Error:", error)
            }
        }
    }

    func fetchExpenses() -> [Expense] {
        dbQueue.sync {
            do {
                let query = try database.createQuery(
                    "SELECT META().id, * FROM \(collectionName) WHERE type = 'expense' ORDER BY date DESC"
                )

                let results = try query.execute()
                var expenses: [Expense] = []

                for result in results {
                    if let dict = result.dictionary(at: 1),
                       let expense = mapToExpense(dict) {
                        expenses.append(expense)
                    }
                }

                return expenses

            } catch {
                print("Fetch Error:", error)
                return []
            }
        }
    }

    func updateExpense(_ updated: Expense) {
        dbQueue.sync {
            do {
                let collection = try expensesCollection()
                let docId = updated.id.uuidString

                guard let doc = try collection.document(id: docId) else {
                    // Document doesn't exist, create it
                    let newDoc = createDocument(from: updated)
                    try collection.save(document: newDoc)
                    return
                }

                let mutableDoc = doc.toMutable()
                mutableDoc.setString(updated.title, forKey: "title")
                mutableDoc.setDouble(updated.amount, forKey: "amount")
                mutableDoc.setString(updated.category.rawValue, forKey: "category")
                mutableDoc.setDate(updated.date, forKey: "date")
                mutableDoc.setString(updated.notes, forKey: "notes")

                try collection.save(document: mutableDoc)

            } catch {
                print("Update Error:", error)
            }
        }
    }

    // MARK: - Helpers

    private func createDocument(from expense: Expense) -> MutableDocument {

        let doc = MutableDocument(id: expense.id.uuidString)
        doc.setString("expense", forKey: "type")
        doc.setString(expense.id.uuidString, forKey: "expenseId")
        doc.setString(expense.title, forKey: "title")
        doc.setDouble(expense.amount, forKey: "amount")
        doc.setString(expense.category.rawValue, forKey: "category")
        doc.setDate(expense.date, forKey: "date")
        doc.setString(expense.notes, forKey: "notes")

        return doc
    }

    private func mapToExpense(_ dict: DictionaryObject) -> Expense? {

        guard let idString = dict.string(forKey: "expenseId"),
              let id = UUID(uuidString: idString),
              let title = dict.string(forKey: "title"),
              let categoryRaw = dict.string(forKey: "category"),
              let category = ExpenseCategory(rawValue: categoryRaw),
              let date = dict.date(forKey: "date")
        else {
            return nil
        }

        let amount = dict.double(forKey: "amount")
        let notes = dict.string(forKey: "notes")

        return Expense(
            id: id,
            title: title,
            amount: amount,
            category: category,
            date: date,
            notes: notes
        )
    }
}
