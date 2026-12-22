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
    let weekTotal: Double
    let monthTotal: Double
    let yearTotal: Double
    @Binding var selectedPeriod: TimePeriod

    var body: some View {
        VStack(spacing: 12) {
            // Hero Total Card
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(selectedPeriod.localizedTitle(using: languageManager).uppercased())
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.secondary)
                        .tracking(1.2)
                        .lineLimit(1)

                    Spacer()

                    Image(systemName: periodIcon(for: selectedPeriod))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Text(currencyManager.format(totalForActivePeriod))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(languageManager.localized(.totalExpenditure))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                    )
            )

            // 3 Equal-Sized Glance Switcher Pills
            HStack(spacing: 8) {
                GlancePill(
                    title: TimePeriod.week.localizedShortTitle(using: languageManager),
                    amount: weekTotal,
                    isSelected: selectedPeriod == .week,
                    action: { selectedPeriod = .week }
                )

                GlancePill(
                    title: TimePeriod.month.localizedShortTitle(using: languageManager),
                    amount: monthTotal,
                    isSelected: selectedPeriod == .month,
                    action: { selectedPeriod = .month }
                )

                GlancePill(
                    title: TimePeriod.year.localizedShortTitle(using: languageManager),
                    amount: yearTotal,
                    isSelected: selectedPeriod == .year,
                    action: { selectedPeriod = .year }
                )
            }
        }
    }

    private var totalForActivePeriod: Double {
        switch selectedPeriod {
        case .week: return weekTotal
        case .month: return monthTotal
        case .year: return yearTotal
        case .all: return yearTotal
        }
    }

    private func periodIcon(for period: TimePeriod) -> String {
        switch period {
        case .week: return "calendar.badge.clock"
        case .month: return "calendar"
        case .year: return "chart.bar.xaxis"
        case .all: return "chart.pie"
        }
    }
}

private struct GlancePill: View {
    @EnvironmentObject private var currencyManager: CurrencyManager
    let title: String
    let amount: Double
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(isSelected ? Color(.systemBackground) : Color.secondary)
                    .lineLimit(1)

                Text(currencyManager.format(amount))
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.primary : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.primary.opacity(isSelected ? 0 : 0.06), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SummaryCardView(
        weekTotal: 150000,
        monthTotal: 450000,
        yearTotal: 2500000,
        selectedPeriod: .constant(.month)
    )
    .padding()
    .environmentObject(LanguageManager())
    .environmentObject(CurrencyManager())
}
