//
//  Expense.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import Foundation
import SwiftData

@Model
final class Expense {
    var id: UUID
    var amount: Double
    var categoryRaw: String
    var date: Date
    var note: String

    var category: ExpenseCategory {
        get {
            ExpenseCategory(rawValue: categoryRaw) ?? .other
        }
        set {
            categoryRaw = newValue.rawValue
        }
    }

    init(
        id: UUID = UUID(),
        amount: Double,
        category: ExpenseCategory,
        date: Date = Date(),
        note: String = ""
    ) {
        self.id = id
        self.amount = amount
        self.categoryRaw = category.rawValue
        self.date = date
        self.note = note
    }
}
