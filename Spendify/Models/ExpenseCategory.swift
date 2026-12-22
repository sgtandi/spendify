//
//  ExpenseCategory.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI

enum ExpenseCategory: String, CaseIterable, Identifiable, Codable {
    case groceries = "Groceries"
    case foodAndDining = "Food & Dining"
    case transportation = "Transportation"
    case shopping = "Shopping"
    case entertainment = "Entertainment"
    case bills = "Bills & Utilities"
    case health = "Health & Wellness"
    case travel = "Travel"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .groceries:
            return "cart.fill"
        case .foodAndDining:
            return "fork.knife"
        case .transportation:
            return "bus.fill"
        case .shopping:
            return "bag.fill"
        case .entertainment:
            return "popcorn.fill"
        case .bills:
            return "doc.text.fill"
        case .health:
            return "heart.fill"
        case .travel:
            return "airplane"
        case .other:
            return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        return .primary
    }

    func localizedTitle(using lang: LanguageManager) -> String {
        switch lang.currentLanguage {
        case .english:
            return englishTitle
        case .indonesian:
            return indonesianTitle
        }
    }

    private var englishTitle: String {
        switch self {
        case .groceries: return "Groceries"
        case .foodAndDining: return "Food & Dining"
        case .transportation: return "Transportation"
        case .shopping: return "Shopping"
        case .entertainment: return "Entertainment"
        case .bills: return "Bills & Utilities"
        case .health: return "Health & Wellness"
        case .travel: return "Travel"
        case .other: return "Other"
        }
    }

    private var indonesianTitle: String {
        switch self {
        case .groceries: return "Bahan Makanan"
        case .foodAndDining: return "Makanan & Minuman"
        case .transportation: return "Transportasi"
        case .shopping: return "Belanja"
        case .entertainment: return "Hiburan"
        case .bills: return "Tagihan & Utilitas"
        case .health: return "Kesehatan"
        case .travel: return "Perjalanan"
        case .other: return "Lainnya"
        }
    }
}
