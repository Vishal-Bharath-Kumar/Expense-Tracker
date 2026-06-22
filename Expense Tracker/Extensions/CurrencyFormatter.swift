//
//  CurrencyFormatter.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import Foundation

extension Double {

    func currencyFormat() -> String {

        return String(format: "$%.2f", self)
    }
}
