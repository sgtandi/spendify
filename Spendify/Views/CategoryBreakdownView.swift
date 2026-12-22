//
//  CategoryBreakdownView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

struct CategoryBreakdownView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    let expenses: [Expense]

    private var totalAmount: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private var categoryTotals: [(category: ExpenseCategory, amount: Double, percentage: Double)] {
        guard totalAmount > 0 else { return [] }

        var grouped: [ExpenseCategory: Double] = [:]
        for exp in expenses {
            grouped[exp.category, default: 0] += exp.amount
        }

        return grouped.map { (cat, amount) in
            let percentage = (amount / totalAmount) * 100
            return (category: cat, amount: amount, percentage: percentage)
        }
        .sorted { $0.amount > $1.amount }
    }

    var body: some View {
        ForEach(categoryTotals, id: \.category.id) { item in
            HStack(spacing: 16) {
                Image(systemName: item.category.icon)
                    .foregroundStyle(.secondary)
                    .frame(width: 28)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            title(for: item.category)
                            Spacer()
                            amount(item.amount)
                        }
                        VStack(alignment: .leading) {
                            title(for: item.category)
                            amount(item.amount)
                        }
                    }

                    ProgressView(value: item.percentage, total: 100)
                        .accessibilityHidden(true)
                }
            }
            .padding(.vertical, 4)
            .accessibilityElement(children: .combine)
            .accessibilityValue("\(Int(item.percentage.rounded()))%")
        }
    }

    private func title(for category: ExpenseCategory) -> some View {
        Text(category.localizedTitle(using: languageManager))
    }

    private func amount(_ value: Double) -> some View {
        Text(currencyManager.format(value))
            .monospacedDigit()
            .foregroundStyle(.secondary)
    }
}

#Preview {
    List {
        CategoryBreakdownView(expenses: [
            Expense(amount: 45000, category: .groceries, date: Date(), note: "Supermarket"),
            Expense(amount: 25000, category: .foodAndDining, date: Date(), note: "Lunch"),
            Expense(amount: 15000, category: .transportation, date: Date(), note: "Train")
        ])
    }
    .modelContainer(for: Expense.self, inMemory: true)
    .environmentObject(LanguageManager())
    .environmentObject(CurrencyManager())
}
