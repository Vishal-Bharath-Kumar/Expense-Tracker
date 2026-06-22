//
//  ExpenseTableViewCell.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import UIKit

extension ExpenseCategory {

    var categoryColor: UIColor {
        switch self {
        case .food: return .systemOrange
        case .travel: return .systemBlue
        case .shopping: return .systemGreen
        case .bills: return .systemTeal
        case .other: return .systemPurple
        }
    }
}

final class ExpenseTableViewCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()

        setupUI()
    }

    private func setupUI() {

        backgroundColor = .clear

        selectionStyle = .none

        cardView.layer.cornerRadius = 16

        cardView.layer.shadowColor =
        UIColor.black.cgColor

        cardView.layer.shadowOpacity = 0.08

        cardView.layer.shadowOffset =
        CGSize(width: 0, height: 2)

        cardView.layer.shadowRadius = 8

        cardView.layer.masksToBounds = false

        iconImageView.layer.cornerRadius = 22

        iconImageView.clipsToBounds = true

        iconImageView.contentMode = .center

        iconImageView.tintColor = .white
    }

    func configure(with expense: Expense) {

        titleLabel.text = expense.title

        categoryLabel.text = expense.category.rawValue

        amountLabel.text =
        expense.amount.currencyFormat()

        dateLabel.text =
        expense.date.formatted()

        iconImageView.image = UIImage(
            systemName: expense.category.iconName
        )

        iconImageView.backgroundColor =
        expense.category.categoryColor
    }
}
