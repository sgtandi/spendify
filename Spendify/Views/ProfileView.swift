//
//  ProfileView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager
    @State private var isShowingOnboardingSheet: Bool = false
    @State private var isShowingGeminiConsent: Bool = false
    @AppStorage("gemini_api_key") private var geminiApiKey: String = ""
    @AppStorage(ReceiptAIService.geminiConsentKey) private var hasGeminiConsent: Bool = false

    private var isGeminiActive: Bool {
        hasGeminiConsent && !geminiApiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Turning the switch on only asks for consent. The setting changes once the user allows it.
    private var geminiToggle: Binding<Bool> {
        Binding(
            get: { hasGeminiConsent },
            set: { isOn in
                if isOn {
                    isShowingGeminiConsent = true
                } else {
                    hasGeminiConsent = false
                }
            }
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Minimalist User Header
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color(.secondarySystemBackground))
                                .frame(width: 72, height: 72)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                                )

                            Image(systemName: "person.fill")
                                .font(.system(size: 26))
                                .foregroundStyle(.primary)
                        }

                        Text(languageManager.localized(.guestUser))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                    }
                    .padding(.top, 16)

                    // Preferences Section
                    VStack(alignment: .leading, spacing: 10) {
                        Text(languageManager.localized(.preferences))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                            .tracking(1.5)

                        VStack(spacing: 0) {
                            // Language Row
                            HStack {
                                Image(systemName: "globe")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.primary)
                                    .frame(width: 22)

                                Text(languageManager.localized(.language))
                                    .font(.system(size: 15))
                                    .foregroundStyle(.primary)

                                Spacer()

                                Menu {
                                    ForEach(AppLanguage.allCases) { lang in
                                        Button {
                                            languageManager.currentLanguage = lang
                                        } label: {
                                            HStack {
                                                Text(lang.displayName)
                                                if languageManager.currentLanguage == lang {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(languageManager.currentLanguage.displayName)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(.secondary)

                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.system(size: 11))
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color(.tertiarySystemBackground))
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            Divider()
                                .overlay(Color.primary.opacity(0.06))

                            // Currency Row
                            HStack {
                                Image(systemName: "banknote")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.primary)
                                    .frame(width: 22)

                                Text(languageManager.localized(.currencyPreference))
                                    .font(.system(size: 15))
                                    .foregroundStyle(.primary)

                                Spacer()

                                Menu {
                                    ForEach(AppCurrency.allCurrencies) { currency in
                                        Button {
                                            currencyManager.setCurrency(currency)
                                        } label: {
                                            HStack {
                                                Text("\(currency.code) (\(currency.symbol)) - \(currency.name)")
                                                if currencyManager.currentCurrency.code == currency.code {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("\(currencyManager.currentCurrency.code) (\(currencyManager.currentCurrency.symbol))")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(.secondary)

                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.system(size: 11))
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color(.tertiarySystemBackground))
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            Divider()
                                .overlay(Color.primary.opacity(0.06))

                            // Review Onboarding Row
                            Button {
                                isShowingOnboardingSheet = true
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 14))
                                        .foregroundStyle(.primary)
                                        .frame(width: 22)

                                    Text(languageManager.localized(.resetOnboarding))
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(.primary)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.plain)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(.secondarySystemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                                )
                        )
                    }

                    // AI Recognition Section
                    VStack(alignment: .leading, spacing: 10) {
                        Text(languageManager.localized(.aiRecognition))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                            .tracking(1.5)

                        VStack(spacing: 0) {
                            // Engine indicator
                            HStack {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.primary)
                                    .frame(width: 22)

                                Text(languageManager.localized(.aiEngine))
                                    .font(.system(size: 15))
                                    .foregroundStyle(.primary)

                                Spacer()

                                Text(isGeminiActive ? "Google Gemini Flash" : languageManager.localized(.appleVisionOnDevice))
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            Divider()
                                .overlay(Color.primary.opacity(0.06))

                            // Gemini opt-in
                            Toggle(isOn: geminiToggle) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localized(.geminiToggle))
                                        .font(.system(size: 15))
                                        .foregroundStyle(.primary)

                                    Text(languageManager.localized(.geminiToggleNote))
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            if hasGeminiConsent {
                                Divider()
                                    .overlay(Color.primary.opacity(0.06))

                                VStack(alignment: .leading, spacing: 8) {
                                    Text(languageManager.localized(.geminiApiKey))
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(.primary)

                                    SecureField(languageManager.localized(.geminiApiKeyPlaceholder), text: $geminiApiKey)
                                        .font(.system(size: 13))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .background(Color(.tertiarySystemBackground))
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(.secondarySystemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                                )
                        )
                    }

                    // Minimalist Footer
                    VStack(spacing: 4) {
                        Text(languageManager.localized(.appVersion))
                            .font(.system(size: 11))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.top, 24)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle(languageManager.localized(.profileTitle))
            .alert(languageManager.localized(.geminiConsentTitle), isPresented: $isShowingGeminiConsent) {
                Button(languageManager.localized(.geminiConsentDecline), role: .cancel) { }
                Button(languageManager.localized(.geminiConsentAllow)) {
                    hasGeminiConsent = true
                }
            } message: {
                Text(languageManager.localized(.geminiConsentMessage))
            }
            .sheet(isPresented: $isShowingOnboardingSheet) {
                OnboardingView {
                    isShowingOnboardingSheet = false
                }
            }
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
