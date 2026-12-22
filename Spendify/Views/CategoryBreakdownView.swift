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
        VStack(alignment: .leading, spacing: 12) {
            Text(languageManager.localized(.breakdown))
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.secondary)
                .tracking(1)
                .textCase(.uppercase)

            if categoryTotals.isEmpty {
                VStack(spacing: 6) {
                    Text(languageManager.localized(.noSpendingRecorded))
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )
            } else {
                VStack(spacing: 14) {
                    ForEach(categoryTotals, id: \.category.id) { item in
                        VStack(spacing: 6) {
                            HStack {
                                Image(systemName: item.category.icon)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.primary)
                                    .frame(width: 18)

                                Text(item.category.localizedTitle(using: languageManager))
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.primary)

                                Spacer()

                                Text(currencyManager.format(item.amount))
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.primary)

                                Text(String(format: "(%.0f%%)", item.percentage))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }

                            // Minimalist monochrome bar
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color.primary.opacity(0.06))
                                        .frame(height: 4)

                                    Capsule()
                                        .fill(Color.primary)
                                        .frame(width: max(geo.size.width * CGFloat(item.percentage / 100), 4), height: 4)
                                }
                            }
                            .frame(height: 4)
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                        )
                )
            }
        }
    }
}

#Preview {
    CategoryBreakdownView(expenses: [
        Expense(amount: 45000, category: .groceries, date: Date(), note: "Supermarket"),
        Expense(amount: 25000, category: .foodAndDining, date: Date(), note: "Lunch"),
        Expense(amount: 15000, category: .transportation, date: Date(), note: "Train")
    ])
    .padding()
    .modelContainer(for: Expense.self, inMemory: true)
    .environmentObject(LanguageManager())
    .environmentObject(CurrencyManager())
}
