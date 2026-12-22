//
//  SpendifyApp.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

@main
struct SpendifyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Expense.self)
    }
}
