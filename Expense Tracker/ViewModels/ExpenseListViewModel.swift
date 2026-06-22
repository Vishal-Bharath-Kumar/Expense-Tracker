//
//  ExpenseListViewModel.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import Foundation

final class ExpenseListViewModel {

    // MARK: - Properties

    private(set) var expenses: [Expense] = []

    var filteredExpenses: [Expense] = []

    var selectedCategory: ExpenseCategory?

    // MARK: - Computed Properties

    var totalExpense: Double {

        filteredExpenses.reduce(0) {
            $0 + $1.amount
        }
    }

    // MARK: - Load Expenses

    func fetchExpenses() {

        expenses = StorageManager.shared.fetchExpenses()

        applyFilter()
    }

    // MARK: - Filter

    func applyFilter() {

        guard let category = selectedCategory else {

            filteredExpenses = expenses
            return
        }

        filteredExpenses = expenses.filter {
            $0.category == category
        }
    }

    // MARK: - Delete

    func deleteExpense(at index: Int) {

        let expense = filteredExpenses[index]

        expenses.removeAll {
            $0.id == expense.id
        }

        StorageManager.shared.deleteExpense(expense)

        applyFilter()
    }

    // MARK: - Save

    func saveExpense(_ expense: Expense) {

        expenses.append(expense)

        StorageManager.shared.saveExpense(expense)

        applyFilter()
    }

    // MARK: - Update

    func updateExpense(_ updated: Expense) {

        if let index = expenses.firstIndex(
            where: { $0.id == updated.id }
        ) {
            expenses[index] = updated

            StorageManager.shared.updateExpense(updated)

            applyFilter()
        }
    }
}
