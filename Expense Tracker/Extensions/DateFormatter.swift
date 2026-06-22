//
//  DateFormatter.swift
//  Expense Tracker
//
//  Created by Vishal Bharath Kumar on 13/05/26.
//

import Foundation

extension Date {

    func formatted() -> String {

        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        return formatter.string(from: self)
    }

    func formattedWithDay() -> String {

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy (EEEE)"

        return formatter.string(from: self)
    }
}
