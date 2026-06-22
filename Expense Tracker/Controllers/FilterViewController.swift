//
//  FilterViewController.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 14/05/26.
//

import UIKit

protocol FilterViewControllerDelegate: AnyObject {
    func didSelectCategory(_ category: ExpenseCategory?)
}

final class FilterViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    weak var delegate: FilterViewControllerDelegate?

    var selectedCategory: ExpenseCategory?

    private let categories = ExpenseCategory.allCases

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemGroupedBackground

        setupNavigationBar()
        setupTableView()
    }

    private func setupNavigationBar() {

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemPurple
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]

        navigationController?.navigationBar
            .standardAppearance = appearance
        navigationController?.navigationBar
            .scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
    }

    private func setupTableView() {

        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .systemGroupedBackground
    }

    @IBAction func doneTapped(_ sender: UIBarButtonItem) {

        delegate?.didSelectCategory(selectedCategory)
        dismiss(animated: true)
    }
}

// MARK: - UITableView

extension FilterViewController:
UITableViewDelegate,
UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return categories.count + 1
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "FilterCell",
            for: indexPath
        )

        var content = cell.defaultContentConfiguration()

        if indexPath.row == 0 {
            content.text = "All Categories"
            content.image = UIImage(
                systemName: "line.3.horizontal.decrease.circle"
            )
            content.imageProperties.tintColor = .systemPurple
            cell.accessoryType =
            selectedCategory == nil ? .checkmark : .none
        } else {
            let category = categories[indexPath.row - 1]
            content.text = category.rawValue

            content.image = UIImage(
                systemName: category.iconName
            )
            content.imageProperties.tintColor =
            category.categoryColor

            cell.accessoryType =
            selectedCategory == category ? .checkmark : .none
        }

        cell.contentConfiguration = content
        cell.tintColor = .systemPurple

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath, animated: true
        )

        if indexPath.row == 0 {
            selectedCategory = nil
        } else {
            selectedCategory = categories[indexPath.row - 1]
        }

        tableView.reloadData()
    }

    func tableView(
        _ tableView: UITableView,
        titleForFooterInSection section: Int
    ) -> String? {

        return "Select a category to filter your expenses."
    }
}
