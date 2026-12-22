//
//  CurrencyManager.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import Combine

struct AppCurrency: Identifiable, Hashable {
    let id: String
    let code: String
    let symbol: String
    let name: String
    let localeIdentifier: String

    static let allCurrencies: [AppCurrency] = [
        AppCurrency(id: "IDR", code: "IDR", symbol: "Rp", name: "Indonesian Rupiah", localeIdentifier: "id_ID"),
        AppCurrency(id: "USD", code: "USD", symbol: "$", name: "US Dollar", localeIdentifier: "en_US"),
        AppCurrency(id: "EUR", code: "EUR", symbol: "€", name: "Euro", localeIdentifier: "fr_FR"),
        AppCurrency(id: "SGD", code: "SGD", symbol: "S$", name: "Singapore Dollar", localeIdentifier: "en_SG"),
        AppCurrency(id: "MYR", code: "MYR", symbol: "RM", name: "Malaysian Ringgit", localeIdentifier: "ms_MY"),
        AppCurrency(id: "GBP", code: "GBP", symbol: "£", name: "British Pound", localeIdentifier: "en_GB"),
        AppCurrency(id: "JPY", code: "JPY", symbol: "¥", name: "Japanese Yen", localeIdentifier: "ja_JP"),
        AppCurrency(id: "AUD", code: "AUD", symbol: "A$", name: "Australian Dollar", localeIdentifier: "en_AU")
    ]

    static var defaultCurrency: AppCurrency {
        let currentCode = Locale.current.currency?.identifier ?? "IDR"
        return allCurrencies.first { $0.code == currentCode } ?? allCurrencies[0]
    }
}

final class CurrencyManager: ObservableObject {
    @Published var currentCurrency: AppCurrency {
        didSet {
            UserDefaults.standard.set(currentCurrency.code, forKey: "app_currency_code")
        }
    }

    init() {
        if let savedCode = UserDefaults.standard.string(forKey: "app_currency_code"),
           let found = AppCurrency.allCurrencies.first(where: { $0.code == savedCode }) {
            self.currentCurrency = found
        } else {
            self.currentCurrency = AppCurrency.defaultCurrency
        }
    }

    func setCurrency(_ currency: AppCurrency) {
        withAnimation(.easeInOut(duration: 0.2)) {
            self.currentCurrency = currency
        }
    }

    func format(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currentCurrency.code
        formatter.currencySymbol = currentCurrency.symbol
        formatter.locale = Locale(identifier: currentCurrency.localeIdentifier)
        
        // For currencies without minor units like IDR or JPY
        if currentCurrency.code == "IDR" || currentCurrency.code == "JPY" {
            formatter.maximumFractionDigits = 0
            formatter.minimumFractionDigits = 0
        } else {
            formatter.maximumFractionDigits = 2
            formatter.minimumFractionDigits = 2
        }

        return formatter.string(from: NSNumber(value: amount)) ?? "\(currentCurrency.symbol) \(String(format: "%.0f", amount))"
    }
}
