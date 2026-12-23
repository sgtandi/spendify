//
//  ReceiptTextReader.swift
//  Spendify
//

import CoreImage
import Foundation
import Vision

/// Reads receipts on the device: recognizes the text, rebuilds the printed rows, then finds
/// the store, date, items and total.
nonisolated enum ReceiptTextReader {
    struct Page {
        let image: CGImage
        let orientation: CGImagePropertyOrientation
    }

    @concurrent
    static func read(_ pages: [Page]) async throws -> ScannedReceipt {
        var rows: [Row] = []
        for page in pages {
            let pageRows = try bestRows(for: page)
            // Overlapping photos of a long receipt repeat rows, so keep each priced row once.
            let seen = Set(rows.filter { !$0.amounts.isEmpty }.map(\.text))
            rows += pageRows.filter { !seen.contains($0.text) }
        }
        guard !rows.isEmpty else { throw ReceiptScanError.noTextFound }
        return receipt(from: rows)
    }

    // MARK: - Text recognition

    struct Row {
        let text: String
        let height: CGFloat
        let confidence: Double
        let amounts: [Amount]

        var letterCount: Int { text.filter(\.isLetter).count }
    }

    /// Tries the page as given, then with more contrast, then turned, until a total is found.
    private static func bestRows(for page: Page) throws -> [Row] {
        let first = try rows(in: page.image, orientation: page.orientation)
        if labeledTotal(in: first) != nil { return first }

        var best = first
        func consider(_ candidate: [Row]) -> Bool {
            if labeledTotal(in: candidate) != nil {
                best = candidate
                return true
            }
            if score(candidate) > score(best) { best = candidate }
            return false
        }

        if let enhanced = enhanced(page.image),
           consider(try rows(in: enhanced, orientation: page.orientation)) {
            return best
        }
        for turn in [CGImagePropertyOrientation.right, .left, .down] {
            guard let turned = rotated(page.image, from: page.orientation, by: turn) else { continue }
            if consider(try rows(in: turned, orientation: .up)) { return best }
        }
        return best
    }

    private static func score(_ rows: [Row]) -> Double {
        rows.reduce(0) { $0 + Double($1.text.count) * $1.confidence }
    }

    private static func enhanced(_ image: CGImage) -> CGImage? {
        let input = CIImage(cgImage: image)
        let output = input
            .applyingFilter("CIDocumentEnhancer", parameters: ["inputAmount": 1.0])
        return CIContext().createCGImage(output, from: input.extent)
    }

    private static func rotated(
        _ image: CGImage,
        from orientation: CGImagePropertyOrientation,
        by turn: CGImagePropertyOrientation
    ) -> CGImage? {
        let output = CIImage(cgImage: image).oriented(orientation).oriented(turn)
        return CIContext().createCGImage(output, from: output.extent)
    }

    private struct Fragment {
        let text: String
        let left: CGFloat
        let middle: CGFloat
        let height: CGFloat
        let confidence: Double
    }

    private static func rows(in image: CGImage, orientation: CGImagePropertyOrientation) throws -> [Row] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // Correction rewrites prices and store names it does not know.
        request.usesLanguageCorrection = false
        request.recognitionLanguages = ["en-US", "id-ID"]
        try VNImageRequestHandler(cgImage: image, orientation: orientation).perform([request])

        let isSideways = [.left, .right, .leftMirrored, .rightMirrored].contains(orientation)
        let width = CGFloat(isSideways ? image.height : image.width)
        let height = CGFloat(isSideways ? image.width : image.height)
        func pixels(_ point: CGPoint) -> CGPoint {
            CGPoint(x: point.x * width, y: (1 - point.y) * height)
        }

        let observations = (request.results ?? []).filter { !$0.topCandidates(1).isEmpty }

        // Each observation's corners follow its reading direction, so together they show how far
        // the receipt is turned, whether slightly tilted, sideways or upside down.
        let directions = observations.map { observation -> (angle: CGFloat, length: CGFloat) in
            let start = pixels(observation.topLeft), end = pixels(observation.topRight)
            return (atan2(end.y - start.y, end.x - start.x), hypot(end.x - start.x, end.y - start.y))
        }
        let turn = atan2(
            directions.reduce(0) { $0 + sin($1.angle) * $1.length },
            directions.reduce(0) { $0 + cos($1.angle) * $1.length }
        )
        // Short words often come back perfectly level even when the receipt is tilted, so the
        // median of the rest is a better guide than the average.
        let offsets = directions
            .map { (angle: atan2(sin($0.angle - turn), cos($0.angle - turn)), length: $0.length, isLevel: abs(sin(2 * $0.angle)) < 0.002) }
            .sorted { $0.angle < $1.angle }
        let tilted = offsets.filter { !$0.isLevel }
        let measured = tilted.reduce(0) { $0 + $1.length } > offsets.reduce(0) { $0 + $1.length } * 0.5 ? tilted : offsets
        var remaining = measured.reduce(0) { $0 + $1.length } / 2
        let offset = measured.first { remaining -= $0.length; return remaining <= 0 }?.angle ?? 0
        let angle = turn + offset
        func upright(_ point: CGPoint) -> CGPoint {
            let point = pixels(point)
            return CGPoint(x: point.x * cos(angle) + point.y * sin(angle), y: point.y * cos(angle) - point.x * sin(angle))
        }

        let fragments = observations.map { observation in
            let candidate = observation.topCandidates(1)[0]
            let corners = [observation.topLeft, observation.topRight, observation.bottomLeft, observation.bottomRight].map(upright)
            return Fragment(
                text: candidate.string.trimmingCharacters(in: .whitespacesAndNewlines),
                left: corners.map(\.x).min() ?? 0,
                middle: corners.map(\.y).reduce(0, +) / 4,
                height: hypot(corners[2].x - corners[0].x, corners[2].y - corners[0].y),
                confidence: Double(candidate.confidence)
            )
        }.sorted { $0.middle < $1.middle }

        var groups: [[Fragment]] = []
        for fragment in fragments {
            if let last = groups.last {
                let middle = last.map(\.middle).reduce(0, +) / CGFloat(last.count)
                let reach = min(fragment.height, last.map(\.height).min() ?? 0) * 0.6
                if abs(fragment.middle - middle) < reach {
                    groups[groups.count - 1].append(fragment)
                    continue
                }
            }
            groups.append([fragment])
        }

        return groups.map { group in
            let ordered = group.sorted { $0.left < $1.left }
            let text = ordered.map(\.text).joined(separator: " ")
            return Row(
                text: text,
                height: ordered.map(\.height).max() ?? 0,
                confidence: ordered.map(\.confidence).reduce(0, +) / Double(ordered.count),
                amounts: amounts(in: text)
            )
        }
    }

    // MARK: - Amounts

    struct Amount {
        let value: Double
        /// Written like money, with a separator or currency sign, rather than a bare number.
        let isFormatted: Bool
        let isNegative: Bool
        let start: Int
    }

    /// Faint zeros can come back as accented or non-Latin letters, such as "38,900šŚ" or "450.00îŘ".
    private static func repairingDigits(in line: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: #"(\d[.,])(\d{0,3})([^\x00-\x7F\s$€£¥]+|[eoOQ]{1,3}(?![A-Za-z]))+"#) else { return line }
        var text = line
        for match in regex.matches(in: line, range: NSRange(line.startIndex..., in: line)).reversed() {
            guard let range = Range(match.range, in: text),
                  let lead = Range(match.range(at: 1), in: text),
                  let digits = Range(match.range(at: 2), in: text) else { continue }
            // Two digits after an earlier separator are cents; otherwise the group has three.
            let before = text[..<lead.lowerBound].suffix(4)
            let isCents = text[lead].last == "," && before.contains(".") || text[lead].last == "." && before.contains(",")
            let length = isCents ? 2 : 3
            let group = String(text[digits]).padding(toLength: max(length, text[digits].count), withPad: "0", startingAt: 0)
            text.replaceSubrange(range, with: text[lead] + group)
        }
        return text
    }

    static func amounts(in line: String) -> [Amount] {
        // Letters misread inside numbers, such as "3O.OOO", and stray spaces, such as "30. 000".
        var text = repairingDigits(in: line)
        for (pattern, digit) in [(#"(?<=\d|\d[.,])[OoQ]|[OoQ](?=[.,]?\d)"#, "0"), (#"(?<=\d|\d[.,])[Il|]|(?<=\s)[Il|](?=[.,]?\d)"#, "1")] {
            for _ in 0..<3 { text = text.replacingOccurrences(of: pattern, with: digit, options: .regularExpression) }
        }
        text = text.replacingOccurrences(of: #"(\d)([.,])\s(?=\d{3}(?!\d))"#, with: "$1$2", options: .regularExpression)

        let pattern = #"(?<![\w.,:/*#])(-\s*)?((?:Rp|IDR|USD|SGD|MYR|EUR|GBP|JPY|AUD|RM|S\$|A\$|[$€£¥])[.:]?\s*)?(-)?(\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{1,2})?|\d+(?:[.,]\d{1,2})?)(?![\w%/:]|[.,]\d|-\d)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { return [] }

        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { match in
            guard let range = Range(match.range(at: 4), in: text) else { return nil }
            let number = String(text[range])
            guard number.filter(\.isNumber).count <= 11,
                  let value = AmountParser.value(of: number) else { return nil }
            let hasCurrency = match.range(at: 2).location != NSNotFound
            return Amount(
                value: value,
                isFormatted: hasCurrency || number.contains(".") || number.contains(","),
                isNegative: match.range(at: 1).location != NSNotFound || match.range(at: 3).location != NSNotFound,
                start: text.distance(from: text.startIndex, to: Range(match.range, in: text)?.lowerBound ?? range.lowerBound)
            )
        }
    }

    // MARK: - Total

    private static let countWords: Set<String> = ["item", "items", "qty", "pcs", "barang", "produk", "quantity"]
    private static let savingWords: Set<String> = [
        "disc", "discount", "diskon", "hemat", "potongan", "saving", "savings", "saved", "poin", "point", "points",
        "ppn", "pajak", "tax", "vat", "gst", "dpp", "service", "voucher", "promo", "rounding", "pembulatan"
    ]
    private static let cashWords: Set<String> = ["tunai", "cash", "bayar", "dibayar", "paid", "tendered"]
    private static let changeWords: Set<String> = ["kembali", "kembalian", "change", "kembal", "kmbl"]
    private static let paymentWords: Set<String> = [
        "debit", "debet", "credit", "kredit", "visa", "mastercard", "card", "kartu", "qris", "gopay", "ovo", "dana",
        "shopeepay", "linkaja", "edc", "bca", "bri", "bni", "mandiri", "transfer", "amex", "cashless", "emoney", "flazz"
    ]
    private static let strongTotals = [
        "grand total", "total bayar", "total pembayaran", "total belanja", "total tagihan", "total harga", "jumlah total",
        "total jumlah", "total akhir", "total due", "total amount", "total penjualan", "amount due", "balance due",
        "jumlah bayar", "net total", "total transaksi"
    ]

    /// Lowercased words, with digits that stand in for letters in "T0TAL" or "TOTA1" put right.
    private static func words(_ text: String) -> [String] {
        text.lowercased()
            .split { !$0.isLetter && !$0.isNumber }
            .map { word in
                guard word.contains(where: \.isLetter) else { return String(word) }
                let fixed = word.replacingOccurrences(of: "0", with: "o").replacingOccurrences(of: "1", with: "l")
                return ["totai", "totaj", "tota", "iotal", "fotal", "tolal", "totat", "jotal", "ttal", "totl"].contains(fixed) ? "total" : fixed
            }
    }

    private static func totalPriority(_ words: [String]) -> Int? {
        let line = words.joined(separator: " ")
        let set = Set(words)
        let isInclusive = line.contains("total") && (line.contains("incl") || line.contains("termasuk"))
        if !isInclusive, !set.isDisjoint(with: savingWords) { return nil }
        if line.contains("subtotal") || line.contains("sub total") || line.contains("sub ttl") { return 1 }
        if strongTotals.contains(where: line.contains) || set.contains("grandtotal") { return 4 }
        if set.contains("total") { return 3 }
        if !set.isDisjoint(with: ["jumlah", "tagihan", "netto", "nett", "ttl"]) { return 2 }
        return nil
    }

    private static func amount(at index: Int, in rows: [Row], isCount: Bool = false) -> Double? {
        if let amount = rows[index].amounts.last(where: { $0.value > 0 && !$0.isNegative }) {
            return isCount && !amount.isFormatted ? nil : amount.value
        }
        // The amount can be printed on its own just below the label.
        guard !isCount, index + 1 < rows.count, rows[index + 1].letterCount <= 3 else { return nil }
        return rows[index + 1].amounts.last { $0.value > 0 && !$0.isNegative }?.value
    }

    private static func labeledTotal(in rows: [Row]) -> (value: Double, row: Int)? {
        var candidates: [(priority: Int, value: Double, row: Int)] = []
        for (index, row) in rows.enumerated() {
            let words = words(row.text)
            guard let priority = totalPriority(words) else { continue }
            let isCount = !Set(words).isDisjoint(with: countWords)
            if let value = amount(at: index, in: rows, isCount: isCount) {
                candidates.append((isCount ? min(priority, 2) : priority, value, index))
            }
        }

        // Cash minus change is what was paid, so it settles which candidate is right.
        if let paid = paidFromChange(in: rows),
           let match = candidates.last(where: { abs($0.value - paid) < 0.011 }) {
            return (match.value, match.row)
        }
        guard let top = candidates.map(\.priority).max(),
              let best = candidates.filter({ $0.priority == top }).max(by: { $0.value < $1.value }) else { return nil }
        // A total that lost its first digits, such as "3.500" for "73.500".
        if let paid = paidFromChange(in: rows), paid > best.value,
           String(Int(paid)).hasSuffix(String(Int(best.value))) {
            return (paid, best.row)
        }
        return (best.value, best.row)
    }

    private static func paidFromChange(in rows: [Row]) -> Double? {
        guard let change = rows.indices.last(where: { !Set(words(rows[$0].text)).isDisjoint(with: changeWords) }),
              let changeValue = rows[change].amounts.last?.value,
              let cash = rows[..<change].indices.last(where: {
                  let words = words(rows[$0].text)
                  return !words.contains("total") && !Set(words).isDisjoint(with: cashWords)
              }),
              let cashValue = rows[cash].amounts.last?.value,
              cashValue > changeValue else { return nil }
        return cashValue - changeValue
    }

    private static func total(in rows: [Row], items: [ReceiptItem]) -> Double {
        if let labeled = labeledTotal(in: rows) { return labeled.value }
        if let paid = paidFromChange(in: rows) { return paid }
        if let payment = rows.last(where: { !Set(words($0.text)).isDisjoint(with: paymentWords) && $0.amounts.contains(where: \.isFormatted) }),
           let value = payment.amounts.last(where: \.isFormatted)?.value, value > 0 {
            return value
        }
        let sum = items.reduce(0) { $0 + $1.price }
        if sum > 0 { return sum }
        return rows.flatMap(\.amounts).filter { $0.isFormatted && !$0.isNegative }.map(\.value).max() ?? 0
    }

    // MARK: - Items

    private static let nonItemWords: Set<String> = savingWords.union(cashWords).union(changeWords).union(paymentWords).union([
        "total", "subtotal", "jumlah", "tagihan", "balance", "charge", "pb1", "pbl", "tip", "harga", "volume", "telp", "tel", "phone",
        "fax", "npwp", "kasir", "cashier", "table", "meja", "pax", "tgl", "tanggal", "date", "jam", "time", "waktu",
        "shift", "trans", "receipt", "invoice", "order", "bon", "jl", "jalan", "operator", "member", "layanan"
    ])

    private static func items(in rows: [Row], total: Double?) -> [ReceiptItem] {
        let end = rows.firstIndex { totalPriority(words($0.text)) != nil } ?? rows.count
        let body = rows[..<end]
        let usesSeparators = rows.contains { $0.amounts.contains(where: \.isFormatted) }
        var items: [ReceiptItem] = []
        var pendingName: String?

        for row in body {
            let rowWords = words(row.text)
            guard Set(rowWords).isDisjoint(with: nonItemWords), ReceiptDateParser.date(in: row.text) == nil else {
                pendingName = nil
                continue
            }
            guard let price = row.amounts.last, price.value > 0,
                  price.isFormatted || (!usesSeparators && price.value >= 100) else {
                pendingName = row.letterCount >= 3 ? row.text : nil
                continue
            }
            if price.isNegative { continue }
            if let total, price.value > total + 0.011 { continue }

            // The name ends where the prices start; a quantity and unit price can sit between them.
            let nameEnd = row.amounts.first { $0.isFormatted && $0.start > 0 }?.start ?? price.start
            var name = String(row.text.prefix(nameEnd))
            var quantity = 1
            var unitPrice = row.amounts.dropLast().last { $0.isFormatted && $0.value > 0 }?.value

            if let match = name.firstMatch(of: #/\s+(\d{3,})\s*$/#) {
                unitPrice = Double(match.1)
                name.removeSubrange(match.range)
            }
            if let match = name.firstMatch(of: #/^\s*(\d{1,2})\s*[xX×]?\s+(?=\D)/#), let value = Int(match.1), value > 0 {
                quantity = value
                name.removeSubrange(match.range)
            } else if let match = name.firstMatch(of: #/(?:^|\s+)[xX×@]?\s*(\d{1,2})\s*[xX×@]*\s*$/#), let value = Int(match.1), value > 0 {
                quantity = value
                name.removeSubrange(match.range)
            }
            if quantity == 1, let unitPrice, unitPrice < price.value {
                let count = price.value / unitPrice
                if count == count.rounded(), count < 100 { quantity = Int(count) }
            }
            name = name
                .replacingOccurrences(of: #"^\d{1,2}[.)]\s*"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "-:.,*=@|")))

            // A line such as "0,850 KG x 45.000" describes the item named above it.
            let isMeasure = name.wholeMatch(of: #/[\d.,\s]+(?i:kg|gr|g|ltr|l|pcs|pc|x|×|@|\s)*/#) != nil
            if isMeasure || name.filter(\.isLetter).count < 2 {
                guard let pending = pendingName else { continue }
                name = pending
            }
            pendingName = nil
            items.append(ReceiptItem(name: name, quantity: quantity, price: price.value))
        }
        return items
    }

    // MARK: - Store, date and category

    private static let nonStoreWords: Set<String> = nonItemWords.union([
        "struk", "nota", "bill", "welcome", "selamat", "datang", "thank", "you", "copy", "original", "customer", "server",
        "street", "st", "ave", "blvd", "rd", "road", "www", "http", "https", "com", "id", "terminal", "pos", "guest", "no", "open", "buka"
    ])

    private static func merchant(in rows: [Row]) -> String {
        let end = rows.firstIndex { ReceiptDateParser.date(in: $0.text) != nil || $0.amounts.contains(where: \.isFormatted) } ?? rows.count
        let candidates = rows.prefix(max(min(end, 6), 1)).enumerated().filter { _, row in
            row.text.count <= 40
                && row.letterCount >= 3
                && Double(row.letterCount) >= Double(row.text.filter { !$0.isWhitespace }.count) * 0.6
                && Set(words(row.text)).isDisjoint(with: nonStoreWords)
        }
        // The store comes first unless something below it is clearly larger.
        let first = candidates.first?.element
        let best = candidates.first { $0.element.height > (first?.height ?? 0) * 1.6 }?.element ?? first
        return best?.text.trimmingCharacters(in: CharacterSet.alphanumerics.inverted) ?? "Receipt"
    }

    private static func date(in rows: [Row]) -> Date? {
        // Dots also separate times and tax numbers, so look for clearer dates first.
        let isUS = rows.contains { $0.text.firstMatch(of: #/(?:^|\s)\$\s?\d/#) != nil }
        return rows.lazy.compactMap { ReceiptDateParser.date(in: $0.text, allowsDots: false, monthFirst: isUS) }.first
            ?? rows.lazy.compactMap { ReceiptDateParser.date(in: $0.text, monthFirst: isUS) }.first
    }

    private static func receipt(from rows: [Row]) -> ScannedReceipt {
        let items = items(in: rows, total: labeledTotal(in: rows)?.value)
        let merchant = merchant(in: rows)
        return ScannedReceipt(
            merchantName: merchant,
            date: date(in: rows) ?? Date(),
            totalAmount: total(in: rows, items: items),
            items: items,
            suggestedCategory: category(merchant: merchant, items: items, rows: rows),
            rawText: rows.map(\.text).joined(separator: "\n"),
            confidence: rows.map(\.confidence).reduce(0, +) / Double(rows.count)
        )
    }

    private static let categoryKeywords: [(ExpenseCategory, [String])] = [
        (.groceries, ["supermarket", "grocery", "groceries", "minimarket", "market", "mart", "indomaret", "alfamart", "alfamidi",
                      "superindo", "hypermart", "carrefour", "transmart", "toko", "beras", "gula", "minyak", "telur", "susu", "sayur",
                      "daging", "buah", "sabun", "milk", "bread", "vegetable", "fruit", "egg", "eggs", "meat"]),
        (.foodAndDining, ["restaurant", "resto", "restoran", "cafe", "coffee", "kopi", "starbucks", "bakery", "burger", "pizza",
                          "mcdonald", "kfc", "bistro", "warung", "warteg", "kitchen", "grill", "sushi", "ramen", "bakso", "sate",
                          "soto", "nasi", "mie", "ayam", "teh", "tea", "latte", "cappuccino", "espresso", "pasta", "steak", "noodle"]),
        (.transportation, ["pertamina", "spbu", "shell", "pertalite", "pertamax", "solar", "bensin", "fuel", "parkir", "parking", "tol",
                           "toll", "grab", "gojek", "uber", "taxi", "taksi", "kereta", "mrt", "lrt", "transjakarta"]),
        (.shopping, ["uniqlo", "zara", "clothing", "fashion", "sepatu", "shoes", "baju", "shirt", "electronic", "electronics", "gadget",
                     "department", "matahari", "ikea", "gramedia", "boutique", "miniso"]),
        (.entertainment, ["cinema", "bioskop", "xxi", "cgv", "movie", "theater", "theatre", "concert", "konser", "arcade", "bowling",
                          "karaoke", "museum", "timezone"]),
        (.bills, ["pln", "pdam", "listrik", "electricity", "internet", "indihome", "telkom", "telkomsel", "indosat", "pulsa", "asuransi", "insurance"]),
        (.health, ["apotek", "apotik", "pharmacy", "klinik", "clinic", "hospital", "dokter", "doctor", "obat", "medicine", "vitamin",
                   "guardian", "watsons", "dental", "optik"]),
        (.travel, ["hotel", "airline", "airlines", "garuda", "airasia", "flight", "resort", "traveloka", "agoda", "airbnb", "villa"])
    ]

    private static func category(merchant: String, items: [ReceiptItem], rows: [Row]) -> ExpenseCategory {
        func best(weighing sources: [(words: [String], weight: Int)]) -> ExpenseCategory? {
            let scores = categoryKeywords.map { category, keywords in
                (category, sources.reduce(0) { sum, source in
                    sum + source.weight * keywords.filter { keyword in
                        source.words.contains { $0 == keyword || (keyword.count >= 6 && $0.contains(keyword)) }
                    }.count
                })
            }
            guard let top = scores.map(\.1).max(), top > 0 else { return nil }
            return scores.first { $0.1 == top }?.0
        }
        return best(weighing: [(words(merchant), 5), (items.flatMap { words($0.name) }, 1)])
            ?? best(weighing: [(rows.flatMap { words($0.text) }, 1)])
            ?? .other
    }
}
