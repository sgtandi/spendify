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

    private var currencySelection: Binding<AppCurrency> {
        Binding(
            get: { currencyManager.currentCurrency },
            set: { currencyManager.setCurrency($0) }
        )
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(languageManager.localized(.preferences)) {
                    Picker(languageManager.localized(.language), selection: $languageManager.currentLanguage) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.displayName).tag(language)
                        }
                    }

                    Picker(languageManager.localized(.currencyPreference), selection: currencySelection) {
                        ForEach(AppCurrency.allCurrencies) { currency in
                            Text("\(currency.code) (\(currency.symbol))").tag(currency)
                        }
                    }
                }

                Section {
                    LabeledContent(
                        languageManager.localized(.aiEngine),
                        value: isGeminiActive ? "Google Gemini" : languageManager.localized(.appleVisionOnDevice)
                    )

                    Toggle(languageManager.localized(.geminiToggle), isOn: geminiToggle)
                        .tint(.green)

                    if hasGeminiConsent {
                        SecureField(languageManager.localized(.geminiApiKeyPlaceholder), text: $geminiApiKey)
                            .textContentType(nil)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                } header: {
                    Text(languageManager.localized(.aiRecognition))
                } footer: {
                    Text(languageManager.localized(hasGeminiConsent ? .geminiKeyNote : .geminiToggleNote))
                }

                Section(languageManager.localized(.about)) {
                    Button(languageManager.localized(.resetOnboarding)) {
                        isShowingOnboardingSheet = true
                    }

                    Link(languageManager.localized(.support), destination: AppLinks.support)
                    Link(languageManager.localized(.privacyPolicy), destination: AppLinks.privacy)
                    Link(languageManager.localized(.termsOfUse), destination: AppLinks.terms)

                    LabeledContent(languageManager.localized(.appVersion), value: appVersion)
                }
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
