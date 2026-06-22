//
//  Expense.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import Foundation

enum ExpenseCategory: String, CaseIterable, Codable {
    case food = "Food"
    case travel = "Travel"
    case shopping = "Shopping"
    case bills = "Bills"
    case other = "Other"

    var iconName: String {
        switch self {
        case .food: return "fork.knife"
        case .travel: return "airplane"
        case .shopping: return "bag.fill"
        case .bills: return "doc.text.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

struct Expense: Codable {

    let id: UUID
    let title: String
    let amount: Double
    let category: ExpenseCategory
    let date: Date
    let notes: String?

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        category: ExpenseCategory,
        date: Date,
        notes: String? = nil
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
        self.notes = notes
    }
}
