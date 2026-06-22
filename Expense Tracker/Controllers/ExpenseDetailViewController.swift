//
//  ExpenseDetailViewController.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 14/05/26.
//

import UIKit

final class ExpenseDetailViewController: UIViewController {

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var cardView: UIView!

    @IBOutlet weak var detailTitleValue: UILabel!
    @IBOutlet weak var detailAmountValue: UILabel!
    @IBOutlet weak var detailCategoryValue: UILabel!
    @IBOutlet weak var detailDateValue: UILabel!
    @IBOutlet weak var detailNotesValue: UILabel!

    @IBOutlet weak var deleteButton: UIButton!

    var expense: Expense!

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground

        navigationController?.navigationBar.tintColor = .systemPurple

        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if let updated = StorageManager.shared
            .fetchExpenses()
            .first(where: { $0.id == expense.id }) {

            expense = updated
        }

        configureData()
    }

    private func setupUI() {

        cardView.layer.cornerRadius = 16
        cardView.layer.borderWidth = 1.5
        cardView.layer.borderColor =
        UIColor.systemPurple.cgColor
        cardView.backgroundColor = .white

        deleteButton.layer.cornerRadius = 12
        deleteButton.backgroundColor = .systemRed
        deleteButton.setTitleColor(.white, for: .normal)
    }

    private func configureData() {

        guard let expense = expense else { return }

        titleLabel.text = expense.title
        categoryLabel.text = expense.category.rawValue
        categoryLabel.textColor = .systemOrange

        amountLabel.text =
        expense.amount.currencyFormat()

        dateLabel.text =
        expense.date.formattedWithDay()

        detailTitleValue.text = expense.title
        detailAmountValue.text =
        expense.amount.currencyFormat()
        detailCategoryValue.text =
        expense.category.rawValue
        detailDateValue.text =
        expense.date.formattedWithDay()
        detailNotesValue.text =
        expense.notes ?? "No notes"

        iconImageView.image = UIImage(
            systemName: expense.category.iconName
        )
        iconImageView.tintColor = .systemOrange
    }

    @IBAction func editTapped(_ sender: UIBarButtonItem) {

        let storyboard = UIStoryboard(
            name: "Main", bundle: nil
        )

        let navVC = storyboard.instantiateViewController(
            withIdentifier: "AddExpenseNavController"
        ) as! UINavigationController

        let addVC = navVC.viewControllers.first
            as! AddExpenseViewController

        addVC.expenseToEdit = expense

        navVC.modalPresentationStyle = .fullScreen

        present(navVC, animated: true)
    }

    @IBAction func deleteTapped(_ sender: UIButton) {

        let alert = UIAlertController(
            title: "Delete Expense",
            message: "Are you sure you want to delete this expense?",
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "Cancel",
                style: .cancel
            )
        )

        alert.addAction(
            UIAlertAction(
                title: "Delete",
                style: .destructive
            ) { [weak self] _ in

                guard let self = self else { return }

                var expenses =
                StorageManager.shared.fetchExpenses()

                expenses.removeAll {
                    $0.id == self.expense.id
                }

                StorageManager.shared.save(expenses)

                self.navigationController?
                    .popViewController(animated: true)
            }
        )

        present(alert, animated: true)
    }
}
