//
//  ContentView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData
import Combine

struct ContentView: View {
    @StateObject private var languageManager = LanguageManager()
    @StateObject private var currencyManager = CurrencyManager()

    @AppStorage("has_completed_onboarding") private var hasCompletedOnboarding: Bool = false
    @State private var isSplashActive: Bool = true

    var body: some View {
        ZStack {
            if hasCompletedOnboarding {
                MainTabView()
                    .transition(.opacity)
            } else if isSplashActive {
                SplashScreenView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        isSplashActive = false
                    }
                }
                .transition(.opacity)
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
                .transition(.asymmetric(insertion: .opacity, removal: .move(edge: .leading)))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: isSplashActive)
        .animation(.easeInOut(duration: 0.35), value: hasCompletedOnboarding)
        .tint(.primary)
        .environmentObject(languageManager)
        .environmentObject(currencyManager)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
