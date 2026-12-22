//
//  MainTabView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @EnvironmentObject private var languageManager: LanguageManager

    var body: some View {
        TabView {
            Tab(languageManager.localized(.tabHome), systemImage: "house") {
                HomeView()
            }

            Tab(languageManager.localized(.tabProfile), systemImage: "gearshape") {
                ProfileView()
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(for: Expense.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let sampleExpenses = [
        Expense(amount: 45000, category: .foodAndDining, date: Date(), note: "Coffee & Pastry"),
        Expense(amount: 120000, category: .groceries, date: Date().addingTimeInterval(-86400), note: "Supermarket groceries")
    ]
    for expense in sampleExpenses {
        container.mainContext.insert(expense)
    }

    return MainTabView()
        .modelContainer(container)
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
