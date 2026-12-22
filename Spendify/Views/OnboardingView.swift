//
//  OnboardingView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import UIKit

struct OnboardingView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    var onFinished: () -> Void

    @State private var currentStep: Int = 1
    @State private var selectedPockets: Set<ExpenseCategory> = [.foodAndDining, .transportation, .entertainment]

    private let availableCurrencies: [AppCurrency] = AppCurrency.allCurrencies

    private let availablePockets: [ExpenseCategory] = [
        .foodAndDining,
        .transportation,
        .entertainment,
        .groceries,
        .shopping,
        .bills
    ]

    private var stepIndicatorText: String {
        switch currentStep {
        case 1: return languageManager.localized(.onboardingStep1Indicator)
        case 2: return languageManager.localized(.onboardingStep2Indicator)
        default: return languageManager.localized(.onboardingStep3Indicator)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Progress Tracker Header (Mid-Fi: Centered text + sharp segmented bar)
            VStack(spacing: 12) {
                ZStack {
                    Text(stepIndicatorText)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)

                    HStack {
                        if currentStep > 1 {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    currentStep -= 1
                                }
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.secondary)
                                    .padding(6)
                            }
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)

                // Segmented Progress Bar (Mid-Fi: 1/3, 2/3, 3/3)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.primary.opacity(0.12))
                            .frame(height: 2)

                        Rectangle()
                            .fill(Color.primary)
                            .frame(width: geo.size.width * (CGFloat(currentStep) / 3.0), height: 2)
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: currentStep)
                    }
                }
                .frame(height: 2)
                .padding(.horizontal, 24)
            }

            // MARK: - 3-Step Interactive Pages
            TabView(selection: $currentStep) {
                step1WelcomeAndCapabilitiesView
                    .tag(1)

                step2CurrencyAndPreferencesView
                    .tag(2)

                step3PocketBudgetingView
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.38, dampingFraction: 0.85), value: currentStep)

            // MARK: - Bottom Persistent Action Bar (Mid-Fi: Full-Width Continue / Enter Dashboard)
            VStack(spacing: 12) {
                Button {
                    if currentStep < 3 {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.85)) {
                            currentStep += 1
                        }
                    } else {
                        finishOnboarding()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(currentStep < 3 ? languageManager.localized(.onboardingContinue) : languageManager.localized(.onboardingFinish))
                            .font(.system(size: 16, weight: .semibold))

                        Image(systemName: currentStep < 3 ? "arrow.right" : "checkmark")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.primary)
                    .foregroundStyle(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .padding(.top, 10)
            .background(Color(.systemBackground))
        }
        .background(Color(.systemBackground).ignoresSafeArea())
    }

    // MARK: - Step 1: WHAT SPENDIFY CAN DO (Mid-Fi)
    private var step1WelcomeAndCapabilitiesView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 26) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(languageManager.localized(.onboardingCapabilitiesHeader))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.primary)
                        .tracking(0.3)

                    Text(languageManager.localized(.onboardingStep1Headline))
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 14)

                // 4 Capability Rows
                VStack(spacing: 22) {
                    capabilityRow(
                        icon: "camera.viewfinder",
                        title: languageManager.localized(.onboardingCapScanTitle),
                        description: languageManager.localized(.onboardingCapScanDesc)
                    )

                    capabilityRow(
                        icon: "tray.2.fill",
                        title: languageManager.localized(.onboardingCapPocketsTitle),
                        description: languageManager.localized(.onboardingCapPocketsDesc)
                    )

                    capabilityRow(
                        icon: "chart.xyaxis.line",
                        title: languageManager.localized(.onboardingCapInsightsTitle),
                        description: languageManager.localized(.onboardingCapInsightsDesc)
                    )

                    capabilityRow(
                        icon: "lock.shield.fill",
                        title: languageManager.localized(.onboardingCapPrivateTitle),
                        description: languageManager.localized(.onboardingCapPrivateDesc)
                    )
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 24)
        }
    }

    private func capabilityRow(icon: String, title: String, description: String) -> some View {
        HStack(alignment: .center, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.primary)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.primary)

                Text(description)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Step 2: SELECT CURRENCY & LANGUAGE (Mid-Fi)
    private var step2CurrencyAndPreferencesView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(languageManager.localized(.onboardingStep2Title))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.primary)
                        .tracking(0.3)

                    Text(languageManager.localized(.onboardingStep2Subtitle))
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 14)

                // Currency Grid Section
                VStack(alignment: .leading, spacing: 10) {
                    Text(languageManager.localized(.currencyPreference))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.primary)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(availableCurrencies) { currency in
                            let isSelected = currencyManager.currentCurrency.code == currency.code

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    currencyManager.setCurrency(currency)
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    Text(currency.symbol)
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .frame(width: 34, height: 32)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                .fill(isSelected ? Color.primary : Color(.systemBackground))
                                        )
                                        .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)

                                    Text(currencyDisplayName(currency))
                                        .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)

                                    Spacer(minLength: 0)

                                    if isSelected {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(Color.primary)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(.secondarySystemBackground))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(isSelected ? Color.primary : Color.clear, lineWidth: 1.5)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // Language Segmented Control Section
                VStack(alignment: .leading, spacing: 10) {
                    Text(languageManager.localized(.language))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.primary)

                    HStack(spacing: 4) {
                        ForEach(AppLanguage.allCases) { lang in
                            let isSelected = languageManager.currentLanguage == lang

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                                    languageManager.currentLanguage = lang
                                }
                            } label: {
                                Text(lang == .english ? "English" : "Indonesian")
                                    .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(isSelected ? Color(.systemBackground) : Color.clear)
                                            .shadow(color: isSelected ? Color.black.opacity(0.06) : Color.clear, radius: 4, x: 0, y: 1)
                                    )
                                    .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(4)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 24)
        }
    }

    private func currencyDisplayName(_ currency: AppCurrency) -> String {
        switch currency.code {
        case "IDR": return "Rupiah"
        case "USD": return "US Dollar"
        case "EUR": return "Euro"
        case "SGD": return "SG Dollar"
        case "MYR": return "Ringgit"
        case "GBP": return "British Pound"
        case "JPY": return "Yen"
        case "AUD": return "AU Dollar"
        default: return currency.name
        }
    }

    // MARK: - Step 3: CHOOSE YOUR POCKETS (Mid-Fi)
    private var step3PocketBudgetingView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(languageManager.localized(.onboardingStep3Title))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.primary)
                        .tracking(0.3)

                    Text(languageManager.localized(.onboardingStep3Subtitle))
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 14)

                // 2x3 Grid of Pockets
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(availablePockets, id: \.id) { category in
                        let isSelected = selectedPockets.contains(category)

                        Button {
                            togglePocket(category)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: category.icon)
                                    .font(.system(size: 20))
                                    .foregroundStyle(.primary)
                                    .frame(width: 24, alignment: .center)

                                Text(category.localizedTitle(using: languageManager))
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)

                                Spacer(minLength: 0)

                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(Color.primary)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 16)
                            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(isSelected ? Color.primary : Color.clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Actions
    private func togglePocket(_ category: ExpenseCategory) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            if selectedPockets.contains(category) {
                if selectedPockets.count > 1 {
                    selectedPockets.remove(category)
                }
            } else {
                selectedPockets.insert(category)
            }
        }
    }

    private func finishOnboarding() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        let pocketIds = selectedPockets.map { $0.rawValue }
        UserDefaults.standard.set(pocketIds, forKey: "primary_pockets")

        withAnimation(.easeInOut(duration: 0.35)) {
            onFinished()
        }
    }
}

#Preview {
    OnboardingView(onFinished: {})
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
