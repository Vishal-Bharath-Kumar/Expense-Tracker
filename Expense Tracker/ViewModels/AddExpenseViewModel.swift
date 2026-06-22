//
//  AddExpenseViewModel.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import Foundation

final class AddExpenseViewModel {

    let categories = ExpenseCategory.allCases

    func validate(
        title: String?,
        amount: String?
    ) -> String? {

        guard let title = title,
              !title.trimmingCharacters(
                in: .whitespaces
              ).isEmpty else {

            return "Please enter title"
        }

        guard let amount = amount,
              Double(amount) != nil else {

            return "Please enter valid amount"
        }

        return nil
    }

    func createExpense(
        title: String,
        amount: String,
        categoryIndex: Int,
        date: Date,
        notes: String? = nil
    ) -> Expense {

        return Expense(
            title: title,
            amount: Double(amount) ?? 0,
            category: categories[categoryIndex],
            date: date,
            notes: notes
        )
    }
}
