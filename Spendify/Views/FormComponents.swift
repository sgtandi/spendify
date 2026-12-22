//
//  FormComponents.swift
//  Spendify
//

import SwiftUI

/// Large currency amount entry shared by the new entry and receipt review forms.
struct AmountField: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    @Binding var text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(currencyManager.currentCurrency.symbol)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            TextField("0", text: $text)
                .keyboardType(.decimalPad)
                .monospacedDigit()
                .accessibilityLabel(languageManager.localized(.amount))
                .onChange(of: text) { _, newValue in
                    let filtered = newValue.filter { "0123456789.,".contains($0) }
                    if filtered != newValue {
                        text = filtered
                    }
                }
        }
        .font(.system(.largeTitle, design: .rounded, weight: .semibold))
    }
}

struct CategoryPicker: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @Binding var selection: ExpenseCategory
    var categories: [ExpenseCategory] = ExpenseCategory.allCases

    var body: some View {
        Picker(selection: $selection) {
            ForEach(categories) { category in
                Label(category.localizedTitle(using: languageManager), systemImage: category.icon)
                    .tag(category)
            }
        } label: {
            Text(languageManager.localized(.category))
        } currentValueLabel: {
            Text(selection.localizedTitle(using: languageManager))
        }
    }
}

/// Full-width primary action. The label uses the background color so it stays
/// readable on the monochrome tint in both light and dark appearance.
struct PrimaryActionButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Label(title, systemImage: systemImage)
                } else {
                    Text(title)
                }
            }
            .fontWeight(.semibold)
            .foregroundStyle(Color(.systemBackground))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }
}
