//
//  ExpenseRowView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

struct ExpenseRowView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            // Minimalist monochrome icon container
            ZStack {
                Circle()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                    )

                Image(systemName: expense.category.icon)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.primary)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(expense.note.isEmpty ? expense.category.localizedTitle(using: languageManager) : expense.note)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    if !expense.note.isEmpty {
                        Text(expense.category.localizedTitle(using: languageManager))
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)

                        Text("•")
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    }

                    Text(expense.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(currencyManager.format(expense.amount))
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 4)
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
