//
//  SummaryCardView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI

struct SummaryCardView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    let total: Double
    @Binding var selectedPeriod: TimePeriod

    private let periods: [TimePeriod] = [.week, .month, .year]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Picker(languageManager.localized(.totalExpenditure), selection: $selectedPeriod) {
                ForEach(periods) { period in
                    Text(period.localizedShortTitle(using: languageManager)).tag(period)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            VStack(alignment: .leading, spacing: 4) {
                Text(languageManager.localized(.totalExpenditure))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(currencyManager.format(total))
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: total))
                    .animation(.default, value: total)
            }
            .accessibilityElement(children: .combine)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    List {
        SummaryCardView(total: 450000, selectedPeriod: .constant(.month))
    }
    .environmentObject(LanguageManager())
    .environmentObject(CurrencyManager())
}
