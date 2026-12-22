//
//  ExpenseRowView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

struct ExpenseRowView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    let expense: Expense

    private var categoryTitle: String {
        expense.category.localizedTitle(using: languageManager)
    }

    private var dateFormat: Date.FormatStyle {
        let format = Date.FormatStyle.dateTime.day().month(.abbreviated).hour().minute()
        return Calendar.current.isDate(expense.date, equalTo: Date(), toGranularity: .year) ? format : format.year()
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: expense.category.icon)
                .foregroundStyle(.secondary)
                .frame(width: 28)
                .accessibilityLabel(categoryTitle)
                .accessibilityHidden(expense.note.isEmpty)

            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(expense.note.isEmpty ? categoryTitle : expense.note)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 1)

                    Text(expense.date, format: dateFormat)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Text(currencyManager.format(expense.amount))
                    .monospacedDigit()
                    .layoutPriority(1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ExpenseRowView(
        expense: Expense(
            amount: 75000,
            category: .groceries,
            date: Date(),
            note: "Weekly Groceries"
        )
    )
    .padding()
    .modelContainer(for: Expense.self, inMemory: true)
    .environmentObject(LanguageManager())
    .environmentObject(CurrencyManager())
}
