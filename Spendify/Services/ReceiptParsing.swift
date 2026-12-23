//
//  ReceiptParsing.swift
//  Spendify
//

import Foundation

nonisolated enum ReceiptDateParser {
    private static let monthPrefixes: [String: Int] = [
        "jan": 1, "feb": 2, "mar": 3, "apr": 4, "may": 5, "mei": 5, "jun": 6, "jul": 7,
        "aug": 8, "agu": 8, "ags": 8, "sep": 9, "oct": 10, "okt": 10, "nov": 11, "dec": 12, "des": 12
    ]

    /// Finds the first believable receipt date in the text. Two-digit years mean 20xx, and dates
    /// in the future or more than ten years old are treated as misreads.
    static func date(
        in text: String,
        allowsDots: Bool = true,
        monthFirst: Bool = false,
        now: Date = Date(),
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> Date? {
        let separator = allowsDots ? "[/.-]" : "[/-]"

        for groups in matches(#"\b(\d{4})\s?"# + separator + #"\s?(\d{1,2})\s?"# + separator + #"\s?(\d{1,2})\b"#, in: text) {
            if let date = date(day: groups[2], month: groups[1], year: groups[0], now: now, calendar: calendar) {
                return date
            }
        }

        for groups in matches(#"\b(\d{1,2})\s?"# + separator + #"\s?(\d{1,2})\s?"# + separator + #"\s?(\d{4}|\d{2})\b"#, in: text) {
            // Day first, as printed in Indonesia, unless the receipt is American.
            let (first, second) = monthFirst ? (1, 0) : (0, 1)
            if let date = date(day: groups[first], month: groups[second], year: groups[2], now: now, calendar: calendar)
                ?? date(day: groups[second], month: groups[first], year: groups[2], now: now, calendar: calendar) {
                return date
            }
        }

        for groups in matches(#"\b(\d{1,2})[\s-]*([A-Za-z]{3,9})[\s,.'-]*(\d{4}|\d{2})\b"#, in: text) {
            if let month = monthNumber(groups[1]),
               let date = date(day: groups[0], month: String(month), year: groups[2], now: now, calendar: calendar) {
                return date
            }
        }

        for groups in matches(#"\b([A-Za-z]{3,9})\.?\s+(\d{1,2}),?\s+(\d{4})\b"#, in: text) {
            if let month = monthNumber(groups[0]),
               let date = date(day: groups[1], month: String(month), year: groups[2], now: now, calendar: calendar) {
                return date
            }
        }

        return nil
    }

    private static func monthNumber(_ name: String) -> Int? {
        monthPrefixes[String(name.lowercased().prefix(3))]
    }

    private static func date(day: String, month: String, year: String, now: Date, calendar: Calendar) -> Date? {
        guard let day = Int(day), let month = Int(month), var year = Int(year) else { return nil }
        if year < 100 { year += 2000 }

        let components = DateComponents(year: year, month: month, day: day)
        guard components.isValidDate(in: calendar),
              let date = calendar.date(from: components),
              let oldest = calendar.date(byAdding: .year, value: -10, to: now),
              date <= now, date >= oldest else {
            return nil
        }
        return date
    }

    private static func matches(_ pattern: String, in text: String) -> [[String]] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { match in
            (1..<match.numberOfRanges).map { index in
                Range(match.range(at: index), in: text).map { String(text[$0]) } ?? ""
            }
        }
    }
}

nonisolated enum AmountParser {
    /// Plain digits for the amount field, with cents only when there are some.
    static func text(for value: Double) -> String {
        String(format: value == value.rounded() ? "%.0f" : "%.2f", value)
    }

    /// Reads an amount written with either "." or "," as the thousands separator.
    /// Groups of exactly three digits are thousands, so "25.000" and "25,000" are both 25000.
    static func value(of string: String) -> Double? {
        let text = string.filter { $0.isASCII && ($0.isNumber || $0 == "." || $0 == ",") }

        if let lastDot = text.lastIndex(of: "."), let lastComma = text.lastIndex(of: ",") {
            let (thousands, decimal) = lastComma > lastDot ? (".", ",") : (",", ".")
            return Double(text
                .replacingOccurrences(of: thousands, with: "")
                .replacingOccurrences(of: decimal, with: "."))
        }

        let parts = text.split(omittingEmptySubsequences: false) { $0 == "." || $0 == "," }
        guard let first = parts.first, parts.count > 1 else { return Double(text) }

        if !first.isEmpty, first != "0", parts.dropFirst().allSatisfy({ $0.count == 3 }) {
            return Double(parts.joined())
        }
        return parts.count == 2 ? Double(parts.joined(separator: ".")) : nil
    }
}
