//
//  TimePeriod.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import Foundation

enum TimePeriod: String, CaseIterable, Identifiable {
    case week = "This Week"
    case month = "This Month"
    case year = "This Year"
    case all = "All Time"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .week: return "Week"
        case .month: return "Month"
        case .year: return "Year"
        case .all: return "All"
        }
    }

    func localizedTitle(using lang: LanguageManager) -> String {
        switch self {
        case .week: return lang.localized(.thisWeek)
        case .month: return lang.localized(.thisMonth)
        case .year: return lang.localized(.thisYear)
        case .all: return lang.localized(.allTime)
        }
    }

    func localizedShortTitle(using lang: LanguageManager) -> String {
        switch self {
        case .week: return lang.localized(.week)
        case .month: return lang.localized(.month)
        case .year: return lang.localized(.year)
        case .all: return lang.localized(.allTime)
        }
    }

    /// Returns the start date for this period relative to the given reference date (defaults to now).
    func startDate(relativeTo now: Date = Date(), calendar: Calendar = .current) -> Date? {
        switch self {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: now)?.start
        case .month:
            return calendar.dateInterval(of: .month, for: now)?.start
        case .year:
            return calendar.dateInterval(of: .year, for: now)?.start
        case .all:
            return nil
        }
    }

    /// Checks if a given date falls within this time period.
    func contains(date: Date, relativeTo now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let start = startDate(relativeTo: now, calendar: calendar) else {
            return true
        }
        return date >= start && date <= now
    }
}
