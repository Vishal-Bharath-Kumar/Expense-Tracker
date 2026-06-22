//
//  AddExpenseViewController.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import UIKit

final class AddExpenseViewController: UIViewController {

    @IBOutlet weak var titleField: UITextField!
    @IBOutlet weak var amountField: UITextField!
    @IBOutlet weak var categoryButton: UIButton!
    @IBOutlet weak var datePicker: UIDatePicker!
    @IBOutlet weak var notesField: UITextField!

    private let viewModel = AddExpenseViewModel()

    private var selectedCategoryIndex: Int = -1

    var expenseToEdit: Expense?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupCategoryButton()
        setupDatePicker()

        if let expense = expenseToEdit {
            prefillData(expense)
        }
    }

    private func setupCategoryButton() {

        categoryButton.layer.cornerRadius = 8
        categoryButton.layer.borderWidth = 1
        categoryButton.layer.borderColor =
        UIColor.systemGray4.cgColor
        categoryButton.contentEdgeInsets =
        UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
    }

    private func setupDatePicker() {

        datePicker.maximumDate = Date()
    }

    private func prefillData(_ expense: Expense) {

        title = "Edit Expense"
        titleField.text = expense.title
        amountField.text = String(expense.amount)
        datePicker.date = expense.date

        notesField.text = expense.notes

        if let index = viewModel.categories.firstIndex(
            of: expense.category
        ) {
            selectedCategoryIndex = index
            categoryButton.setTitle(
                expense.category.rawValue,
                for: .normal
            )
            categoryButton.setTitleColor(
                .label, for: .normal
            )
        }
    }

    @IBAction func categoryButtonTapped(
        _ sender: UIButton
    ) {

        let alert = UIAlertController(
            title: "Select Category",
            message: nil,
            preferredStyle: .actionSheet
        )

        for (index, category) in
            viewModel.categories.enumerated() {

            alert.addAction(
                UIAlertAction(
                    title: category.rawValue,
                    style: .default
                ) { [weak self] _ in

                    self?.selectedCategoryIndex = index
                    self?.categoryButton.setTitle(
                        category.rawValue,
                        for: .normal
                    )
                    self?.categoryButton.setTitleColor(
                        .label, for: .normal
                    )
                }
            )
        }

        alert.addAction(
            UIAlertAction(
                title: "Cancel",
                style: .cancel
            )
        )

        present(alert, animated: true)
    }

    @IBAction func saveTapped(_ sender: UIBarButtonItem) {

        let validationMessage =
        viewModel.validate(
            title: titleField.text,
            amount: amountField.text
        )

        if let message = validationMessage {
            showAlert(message)
            return
        }

        if selectedCategoryIndex < 0 {
            showAlert("Please select a category")
            return
        }

        let notes = notesField.text?.trimmingCharacters(in: .whitespaces)
        let notesValue = (notes?.isEmpty == false) ? notes : nil

        if let existing = expenseToEdit {

            let updated = Expense(
                id: existing.id,
                title: titleField.text ?? "",
                amount: Double(amountField.text ?? "") ?? 0,
                category: viewModel.categories[selectedCategoryIndex],
                date: datePicker.date,
                notes: notesValue
            )

            StorageManager.shared.updateExpense(updated)

        } else {

            let expense = viewModel.createExpense(
                title: titleField.text ?? "",
                amount: amountField.text ?? "",
                categoryIndex: selectedCategoryIndex,
                date: datePicker.date,
                notes: notesValue
            )

            var expenses =
            StorageManager.shared.fetchExpenses()
            expenses.append(expense)
            StorageManager.shared.save(expenses)
        }

        dismiss(animated: true)
    }

    @IBAction func cancelTapped(_ sender: UIBarButtonItem) {

        dismiss(animated: true)
    }

    private func showAlert(_ message: String) {

        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )

        present(alert, animated: true)
    }
}
