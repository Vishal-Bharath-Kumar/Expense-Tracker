//
//  ExpenseListViewController.swift
//  Expense Tracker
//

import UIKit

final class ExpenseListViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var summaryView: UIView!

    // MARK: - ViewModel

    private let viewModel = ExpenseListViewModel()

    // MARK: - Properties
    private let gradientLayer = CAGradientLayer()

    // MARK: - Lifecycle

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        gradientLayer.frame = summaryView.bounds
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupNavigationBar()
        setupTableView()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(syncDidComplete),
            name: .syncCompleted,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(databaseDidChange),
            name: .databaseChanged,
            object: nil
        )
    }

    @objc private func syncDidComplete() {
        loadData()
    }

    @objc private func databaseDidChange() {
        loadData()
    }

    // MARK: - Setup Navigation Bar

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

        let filterButton = UIBarButtonItem(
            image: UIImage(
                systemName: "line.3.horizontal.decrease.circle"
            ),
            style: .plain,
            target: self,
            action: #selector(filterTapped)
        )

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addTapped)
        )

        navigationItem.rightBarButtonItems = [
            addButton, filterButton
        ]
    }

    // MARK: - Setup UI

    private func setupUI() {

        view.backgroundColor = .systemGroupedBackground

        // MARK: Summary Card

        summaryView.layer.cornerRadius = 24

        summaryView.layer.shadowColor =
        UIColor.black.cgColor

        summaryView.layer.shadowOpacity = 0.1

        summaryView.layer.shadowOffset =
        CGSize(width: 0, height: 4)

        summaryView.layer.shadowRadius = 10

        summaryView.layer.masksToBounds = false

        // MARK: Gradient

        gradientLayer.colors = [
            UIColor.systemPurple.cgColor,
            UIColor.systemIndigo.cgColor
        ]

        gradientLayer.startPoint = CGPoint(x: 0, y: 0)

        gradientLayer.endPoint = CGPoint(x: 1, y: 1)

        gradientLayer.cornerRadius = 24

        summaryView.layer.insertSublayer(
            gradientLayer,
            at: 0
        )

        // MARK: Total Label

        totalLabel.textColor = .white

        totalLabel.font = UIFont.systemFont(
            ofSize: 32,
            weight: .bold
        )

        // MARK: TableView

        tableView.backgroundColor = .clear

        tableView.separatorStyle = .none

        tableView.showsVerticalScrollIndicator = false

        tableView.contentInset = UIEdgeInsets(
            top: 8,
            left: 0,
            bottom: 20,
            right: 0
        )
    }

    // MARK: - Setup TableView

    private func setupTableView() {

        tableView.delegate = self
        tableView.dataSource = self

        tableView.rowHeight = 88

        tableView.estimatedRowHeight = 88
    }

    // MARK: - Load Data

    private func loadData() {

        viewModel.fetchExpenses()

        totalLabel.text =
        viewModel.totalExpense.currencyFormat()

        tableView.reloadData()
    }

    // MARK: - Actions

    @objc private func addTapped() {

        performSegue(
            withIdentifier: "toAdd",
            sender: nil
        )
    }

    @objc private func filterTapped() {

        performSegue(
            withIdentifier: "toFilter",
            sender: nil
        )
    }

    // MARK: - Prepare for Segue

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {

        if segue.identifier == "toDetail" {

            let detailVC = segue.destination
                as! ExpenseDetailViewController

            detailVC.expense = sender as? Expense

        } else if segue.identifier == "toFilter" {

            let navVC = segue.destination
                as! UINavigationController

            let filterVC = navVC.viewControllers.first
                as! FilterViewController

            filterVC.selectedCategory =
            viewModel.selectedCategory

            filterVC.delegate = self
        }
    }
}

// MARK: - UITableView

extension ExpenseListViewController:
UITableViewDelegate,
UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return viewModel.filteredExpenses.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "ExpenseTableViewCell",
            for: indexPath
        ) as! ExpenseTableViewCell

        let expense =
        viewModel.filteredExpenses[indexPath.row]

        cell.configure(with: expense)

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        let expense =
        viewModel.filteredExpenses[indexPath.row]

        performSegue(
            withIdentifier: "toDetail",
            sender: expense
        )
    }

    // MARK: - Swipe Delete

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt
        indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { [weak self] _, _, completion in

            guard let self = self else { return }

            self.viewModel.deleteExpense(
                at: indexPath.row
            )

            self.totalLabel.text =
            self.viewModel.totalExpense.currencyFormat()

            tableView.deleteRows(
                at: [indexPath],
                with: .automatic
            )

            completion(true)
        }

        return UISwipeActionsConfiguration(
            actions: [deleteAction]
        )
    }
}

// MARK: - FilterViewControllerDelegate

extension ExpenseListViewController:
FilterViewControllerDelegate {

    func didSelectCategory(
        _ category: ExpenseCategory?
    ) {

        viewModel.selectedCategory = category
        loadData()
    }
}
