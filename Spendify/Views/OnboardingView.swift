//
//  OnboardingView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI

struct OnboardingView: View {
    private enum Step: Hashable {
        case preferences
        case categories
    }

    private struct Feature: Identifiable {
        let icon: String
        let title: LocalizedKey
        let detail: LocalizedKey
        var id: String { icon }
    }

    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    var onFinished: () -> Void

    @State private var path: [Step] = []
    @State private var selectedPockets: Set<ExpenseCategory>

    private let availablePockets: [ExpenseCategory] = [
        .foodAndDining, .transportation, .entertainment, .groceries, .shopping, .bills
    ]

    private let features: [Feature] = [
        Feature(icon: "doc.viewfinder", title: .onboardingCapScanTitle, detail: .onboardingCapScanDesc),
        Feature(icon: "square.grid.2x2", title: .onboardingCapPocketsTitle, detail: .onboardingCapPocketsDesc),
        Feature(icon: "chart.bar", title: .onboardingCapInsightsTitle, detail: .onboardingCapInsightsDesc),
        Feature(icon: "lock", title: .onboardingCapPrivateTitle, detail: .onboardingCapPrivateDesc)
    ]

    init(onFinished: @escaping () -> Void) {
        self.onFinished = onFinished
        let saved = (UserDefaults.standard.stringArray(forKey: "primary_pockets") ?? [])
            .compactMap(ExpenseCategory.init(rawValue:))
        _selectedPockets = State(initialValue: saved.isEmpty ? [.foodAndDining, .transportation, .entertainment] : Set(saved))
    }

    var body: some View {
        NavigationStack(path: $path) {
            featuresStep
                .navigationDestination(for: Step.self) { step in
                    switch step {
                    case .preferences: preferencesStep
                    case .categories: categoriesStep
                    }
                }
        }
        .sensoryFeedback(.selection, trigger: selectedPockets)
    }

    private var featuresStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text(languageManager.localized(.onboardingCapabilitiesHeader))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 12)

                ForEach(features) { feature in
                    HStack(alignment: .top, spacing: 16) {
                        Image(systemName: feature.icon)
                            .font(.title2)
                            .frame(width: 36)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(languageManager.localized(feature.title))
                                .font(.headline)
                            Text(languageManager.localized(feature.detail))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.vertical, 40)
        }
        .safeAreaInset(edge: .bottom) {
            actionButton(.onboardingContinue) { path.append(.preferences) }
        }
    }

    private var preferencesStep: some View {
        Form {
            Section(languageManager.localized(.language)) {
                Picker(languageManager.localized(.language), selection: $languageManager.currentLanguage) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.displayName).tag(language)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            Section {
                ForEach(AppCurrency.allCurrencies) { currency in
                    selectionRow(isSelected: currencyManager.currentCurrency == currency) {
                        currencyManager.setCurrency(currency)
                    } label: {
                        LabeledContent(currency.name, value: currency.symbol)
                    }
                }
            } header: {
                Text(languageManager.localized(.currencyPreference))
            } footer: {
                Text(languageManager.localized(.onboardingStep2Subtitle))
            }
        }
        .navigationTitle(languageManager.localized(.onboardingStep2Title))
        .safeAreaInset(edge: .bottom) {
            actionButton(.onboardingContinue) { path.append(.categories) }
        }
    }

    private var categoriesStep: some View {
        Form {
            Section {
                ForEach(availablePockets) { category in
                    selectionRow(isSelected: selectedPockets.contains(category)) {
                        togglePocket(category)
                    } label: {
                        Label(category.localizedTitle(using: languageManager), systemImage: category.icon)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            } footer: {
                Text(languageManager.localized(.onboardingStep3Subtitle))
            }
        }
        .navigationTitle(languageManager.localized(.onboardingStep3Title))
        .safeAreaInset(edge: .bottom) {
            actionButton(.onboardingFinish) { finishOnboarding() }
        }
    }

    private func actionButton(_ title: LocalizedKey, action: @escaping () -> Void) -> some View {
        PrimaryActionButton(title: languageManager.localized(title), action: action)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
    }

    private func selectionRow<Content: View>(
        isSelected: Bool,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Content
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                label()
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func togglePocket(_ category: ExpenseCategory) {
        if !selectedPockets.contains(category) {
            selectedPockets.insert(category)
        } else if selectedPockets.count > 1 {
            selectedPockets.remove(category)
        }
    }

    private func finishOnboarding() {
        UserDefaults.standard.set(selectedPockets.map(\.rawValue), forKey: "primary_pockets")
        onFinished()
    }
}

#Preview {
    OnboardingView(onFinished: {})
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
