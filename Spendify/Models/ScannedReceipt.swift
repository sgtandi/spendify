//
//  ScannedReceipt.swift
//  Spendify
//
//  Created by Andi Naufal on 05/09/26.
//

import Foundation

nonisolated struct ReceiptItem: Identifiable, Equatable, Hashable {
    let id: UUID
    var name: String
    var quantity: Int
    var price: Double
    var isSelected: Bool

    init(
        id: UUID = UUID(),
        name: String,
        quantity: Int = 1,
        price: Double,
        isSelected: Bool = true
    ) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.price = price
        self.isSelected = isSelected
    }

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.minimumFractionDigits = (price.truncatingRemainder(dividingBy: 1) == 0) ? 0 : 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: price)) ?? String(format: "%.2f", price)
    }
}

nonisolated struct ScannedReceipt: Identifiable, Equatable {
    let id: UUID
    var merchantName: String
    var date: Date
    var totalAmount: Double
    var subtotalAmount: Double?
    var taxAmount: Double?
    var items: [ReceiptItem]
    var suggestedCategory: ExpenseCategory
    var rawText: String
    var confidence: Double

    init(
        id: UUID = UUID(),
        merchantName: String = "",
        date: Date = Date(),
        totalAmount: Double = 0.0,
        subtotalAmount: Double? = nil,
        taxAmount: Double? = nil,
        items: [ReceiptItem] = [],
        suggestedCategory: ExpenseCategory = .groceries,
        rawText: String = "",
        confidence: Double = 1.0
    ) {
        self.id = id
        self.merchantName = merchantName
        self.date = date
        self.totalAmount = totalAmount
        self.subtotalAmount = subtotalAmount
        self.taxAmount = taxAmount
        self.items = items
        self.suggestedCategory = suggestedCategory
        self.rawText = rawText
        self.confidence = confidence
    }

    var selectedItemsTotal: Double {
        items.filter { $0.isSelected }.reduce(0) { $0 + $1.price }
    }

    var effectiveTotal: Double {
        if totalAmount > 0 {
            return totalAmount
        } else if !items.isEmpty {
            return selectedItemsTotal
        }
        return 0.0
    }
}
