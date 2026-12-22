//
//  ReceiptAIService.swift
//  Spendify
//
//  Created by Andi Naufal on 05/09/26.
//

import UIKit
import Vision

enum ReceiptScanError: LocalizedError {
    case imageProcessingFailed
    case noTextFound
    case parsingFailed

    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed:
            return "Unable to process the receipt image."
        case .noTextFound:
            return "No text could be recognized from the image."
        case .parsingFailed:
            return "Could not extract expense details from the receipt."
        }
    }
}

final class ReceiptAIService {
    static let shared = ReceiptAIService()
    static let geminiConsentKey = "gemini_consent_granted"

    private init() {}

    /// Main entry point: Uses Gemini only if the user consented and added an API key, otherwise on-device Vision OCR.
    func scanReceipt(from image: UIImage) async throws -> ScannedReceipt {
        if UserDefaults.standard.bool(forKey: Self.geminiConsentKey),
           let apiKey = UserDefaults.standard.string(forKey: "gemini_api_key")?.trimmingCharacters(in: .whitespacesAndNewlines),
           !apiKey.isEmpty {
            do {
                return try await analyzeWithGemini(image: image, apiKey: apiKey)
            } catch {
                print("Gemini API call failed, falling back to on-device Vision: \(error.localizedDescription)")
            }
        }

        // On-device Apple Vision OCR fallback
        return try await analyzeWithVision(image: image)
    }

    // MARK: - On-Device Apple Vision OCR Pipeline

    private func analyzeWithVision(image: UIImage) async throws -> ScannedReceipt {
        guard let cgImage = image.cgImage else {
            throw ReceiptScanError.imageProcessingFailed
        }

        return try await withCheckedThrowingContinuation { continuation in
            let requestHandler = VNImageRequestHandler(cgImage: cgImage, orientation: image.cgImageOrientation, options: [:])

            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation], !observations.isEmpty else {
                    continuation.resume(throwing: ReceiptScanError.noTextFound)
                    return
                }

                // Group observations by line and position
                let scannedReceipt = self.parseObservations(observations, imageSize: CGSize(width: cgImage.width, height: cgImage.height))
                continuation.resume(returning: scannedReceipt)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["en-US", "id-ID"]

            do {
                try requestHandler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    // MARK: - Heuristic AI Receipt Parsing Engine

    private struct TextFragment {
        let text: String
        let topY: CGFloat
        let leftX: CGFloat
        let height: CGFloat
        let confidence: Float
    }

    private struct TextLine {
        let text: String
        let topY: CGFloat
        let confidence: Float
    }

    private func parseObservations(_ observations: [VNRecognizedTextObservation], imageSize: CGSize) -> ScannedReceipt {
        var fragments: [TextFragment] = []

        for obs in observations {
            if let candidate = obs.topCandidates(1).first {
                // Convert Vision bottom-left coords to standard top-left coords (0 = top, 1 = bottom)
                let topY = 1.0 - (obs.boundingBox.origin.y + obs.boundingBox.height)
                let leftX = obs.boundingBox.origin.x
                fragments.append(TextFragment(
                    text: candidate.string.trimmingCharacters(in: .whitespacesAndNewlines),
                    topY: topY,
                    leftX: leftX,
                    height: obs.boundingBox.height,
                    confidence: candidate.confidence
                ))
            }
        }

        // Sort fragments top-to-bottom
        fragments.sort { $0.topY < $1.topY }

        // Group fragments into lines if they are vertically aligned (same receipt row)
        var rowGroups: [[TextFragment]] = []
        let rowTolerance: CGFloat = 0.018

        for fragment in fragments {
            if let lastIndex = rowGroups.indices.last,
               let firstInRow = rowGroups[lastIndex].first,
               abs(firstInRow.topY - fragment.topY) < rowTolerance {
                rowGroups[lastIndex].append(fragment)
            } else {
                rowGroups.append([fragment])
            }
        }

        // Within each row, sort left-to-right and combine text
        var lines: [TextLine] = []
        for var row in rowGroups {
            row.sort { $0.leftX < $1.leftX }
            let combinedText = row.map(\.text).joined(separator: " ")
            let avgConfidence = row.map(\.confidence).reduce(0, +) / Float(row.count)
            let avgTopY = row.map(\.topY).reduce(0, +) / CGFloat(row.count)
            lines.append(TextLine(text: combinedText, topY: avgTopY, confidence: avgConfidence))
        }

        let fullRawText = lines.map { $0.text }.joined(separator: "\n")

        // 1. Extract Merchant Name
        let merchant = extractMerchant(from: lines)

        // 2. Extract Date
        let date = extractDate(from: lines) ?? Date()

        // 3. Extract Line Items (Item name, Quantity, Price/Cost)
        let items = extractLineItems(from: lines)

        // 4. Extract Total Amount
        let total = extractTotal(from: lines, items: items)

        // 5. Intelligent Category Inference
        let category = inferCategory(merchant: merchant, items: items, rawText: fullRawText)

        let avgConfidence = lines.isEmpty ? 0.9 : Double(lines.map(\.confidence).reduce(0, +) / Float(lines.count))

        return ScannedReceipt(
            merchantName: merchant,
            date: date,
            totalAmount: total,
            subtotalAmount: nil,
            taxAmount: nil,
            items: items,
            suggestedCategory: category,
            rawText: fullRawText,
            confidence: avgConfidence
        )
    }

    private func extractMerchant(from lines: [TextLine]) -> String {
        let ignoreKeywords = [
            "receipt", "tax invoice", "invoice", "struk", "bill", "cash receipt",
            "welcome", "thank you", "order", "table", "guest", "pos", "terminal",
            "tel", "phone", "fax", "jalan", "street", "st.", "ave", "blvd", "rd",
            "http", "www", ".com", ".id", "copy", "original", "customer", "server"
        ]

        // Look within the top 6 lines
        let candidates = lines.prefix(6)
        for line in candidates {
            let lower = line.text.lowercased()
            if lower.count < 3 || lower.count > 40 { continue }
            if extractAmount(from: line.text) != nil { continue }
            if ignoreKeywords.contains(where: { lower.contains($0) }) { continue }
            if containsDatePattern(line.text) { continue }

            // Clean merchant name
            let cleaned = line.text
                .trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            if cleaned.count >= 3 {
                return cleaned
            }
        }

        return "Receipt"
    }

    private func extractDate(from lines: [TextLine]) -> Date? {
        let datePatterns: [String] = [
            #"\b(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})\b"#,
            #"\b(\d{4})[/.-](\d{1,2})[/.-](\d{1,2})\b"#,
            #"\b\d{1,2}\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{2,4}\b"#
        ]

        let formatters: [DateFormatter] = [
            "dd/MM/yyyy", "MM/dd/yyyy", "dd-MM-yyyy", "yyyy-MM-dd",
            "dd/MM/yy", "MM/dd/yy", "dd-MM-yy", "d MMM yyyy", "dd MMMM yyyy",
            "yyyy/MM/dd"
        ].map { format in
            let df = DateFormatter()
            df.dateFormat = format
            df.locale = Locale(identifier: "en_US_POSIX")
            return df
        }

        for line in lines {
            for pattern in datePatterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                   let match = regex.firstMatch(in: line.text, options: [], range: NSRange(line.text.startIndex..., in: line.text)),
                   let range = Range(match.range, in: line.text) {
                    let dateStr = String(line.text[range])
                    for df in formatters {
                        if let parsed = df.date(from: dateStr) {
                            return parsed
                        }
                    }
                }
            }
        }

        return nil
    }

    private func containsDatePattern(_ text: String) -> Bool {
        let pattern = #"\b(\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4}|\d{4}[/.-]\d{1,2}[/.-]\d{1,2})\b"#
        return text.range(of: pattern, options: .regularExpression) != nil
    }

    private func extractLineItems(from lines: [TextLine]) -> [ReceiptItem] {
        var items: [ReceiptItem] = []
        let skipKeywords = [
            "total", "subtotal", "sub-total", "tax", "vat", "gst", "service",
            "cash", "card", "change", "kembali", "tunai", "debit", "visa",
            "mastercard", "balance", "rounding", "discount", "disc", "potongan",
            "tip", "payment", "bayar", "charge", "amount due"
        ]

        for line in lines {
            let lower = line.text.lowercased()
            if skipKeywords.contains(where: { lower.contains($0) }) { continue }

            // Extract trailing or contained price
            if let (name, quantity, price) = parseItemLine(line.text) {
                if price > 0 && !name.isEmpty && name.count >= 2 {
                    items.append(ReceiptItem(name: name, quantity: quantity, price: price))
                }
            }
        }

        return items
    }

    private func parseItemLine(_ text: String) -> (name: String, quantity: Int, price: Double)? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Pattern 1: e.g. "2x Cappuccino 9.00" or "2 x Latte 8.50" or "Cappuccino 4.50"
        let regexPattern = #"^(?:(\d+)\s*[xX]\s+)?(.+?)\s+[$Rp€£]?\s*([0-9]+(?:[.,][0-9]{2,3})*(?:[.,][0-9]{1,2})?)$"#

        if let regex = try? NSRegularExpression(pattern: regexPattern, options: []),
           let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) {

            var quantity = 1
            if match.range(at: 1).location != NSNotFound,
               let qRange = Range(match.range(at: 1), in: trimmed),
               let q = Int(trimmed[qRange]) {
                quantity = max(1, q)
            }

            guard let nameRange = Range(match.range(at: 2), in: trimmed),
                  let priceRange = Range(match.range(at: 3), in: trimmed) else {
                return nil
            }

            var name = String(trimmed[nameRange]).trimmingCharacters(in: .whitespacesAndNewlines)
            // Remove leading bullet/numbering
            name = name.replacingOccurrences(of: #"^\d+[\.\)]\s*"#, with: "", options: .regularExpression)

            let priceStr = String(trimmed[priceRange])
            if let price = parseAmountValue(priceStr) {
                return (name: name, quantity: quantity, price: price)
            }
        }

        // Fallback: Check if line ends with a number
        let components = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
        if components.count >= 2, let last = components.last, let price = parseAmountValue(last) {
            let name = components.dropLast().joined(separator: " ")
            if name.count >= 2 && !name.allSatisfy({ $0.isNumber || $0.isPunctuation }) {
                return (name: name, quantity: 1, price: price)
            }
        }

        return nil
    }

    private func extractTotal(from lines: [TextLine], items: [ReceiptItem]) -> Double {
        let totalKeywords = [
            "grand total", "total bayar", "total", "amount due", "balance due",
            "net amount", "total belanja", "jumlah total", "tagihan"
        ]

        var candidateTotals: [(keywordPriority: Int, amount: Double)] = []

        for (index, line) in lines.enumerated() {
            let lower = line.text.lowercased()

            for (prio, kw) in totalKeywords.enumerated() {
                if lower.contains(kw) {
                    // Try to extract amount from current line
                    if let amount = extractAmount(from: line.text) {
                        candidateTotals.append((keywordPriority: prio, amount: amount))
                    } else if index + 1 < lines.count {
                        // Amount might be on the line immediately below
                        if let nextAmount = extractAmount(from: lines[index + 1].text) {
                            candidateTotals.append((keywordPriority: prio, amount: nextAmount))
                        }
                    }
                    break
                }
            }
        }

        if let best = candidateTotals.sorted(by: { $0.keywordPriority < $1.keywordPriority }).first {
            return best.amount
        }

        // Fallback: If line items exist, sum them
        let itemsSum = items.reduce(0) { $0 + $1.price }
        if itemsSum > 0 {
            return itemsSum
        }

        // Final fallback: Highest detected amount on the receipt
        let allAmounts = lines.compactMap { extractAmount(from: $0.text) }
        return allAmounts.max() ?? 0.0
    }

    private func extractAmount(from text: String) -> Double? {
        let pattern = #"[$Rp€£]?\s*([0-9]+(?:[.,][0-9]{3})*(?:[.,][0-9]{1,2})?)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return parseAmountValue(String(text[range]))
    }

    private func parseAmountValue(_ string: String) -> Double? {
        var cleaned = string
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: "£", with: "")
            .replacingOccurrences(of: "Rp", with: "", options: .caseInsensitive)

        // Handle Indonesian / European format: 15.000,00 or 15.000 -> 15000
        if cleaned.contains(".") && cleaned.contains(",") {
            if cleaned.lastIndex(of: ",")! > cleaned.lastIndex(of: ".")! {
                // e.g. 1.250,50
                cleaned = cleaned.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
            } else {
                // e.g. 1,250.50
                cleaned = cleaned.replacingOccurrences(of: ",", with: "")
            }
        } else if cleaned.contains(",") {
            // e.g. 12,50 (decimal) or 12,000 (thousands)
            let parts = cleaned.split(separator: ",")
            if parts.count == 2 && parts[1].count == 2 {
                cleaned = cleaned.replacingOccurrences(of: ",", with: ".")
            } else if parts.count == 2 && parts[1].count == 3 {
                cleaned = cleaned.replacingOccurrences(of: ",", with: "")
            } else {
                cleaned = cleaned.replacingOccurrences(of: ",", with: ".")
            }
        } else if cleaned.contains(".") {
            // Check if thousands e.g. 15.000 (Indonesian Rupiah without cents)
            let parts = cleaned.split(separator: ".")
            if parts.count == 2 && parts[1].count == 3 && Int(parts[1]) != nil && Int(parts[0]) != nil {
                // Likely thousands separator like 50.000
                // If the app's currency is IDR or number is >= 1000 without decimal, treat as thousand
                let locale = Locale.current
                if locale.currency?.identifier == "IDR" || locale.identifier.contains("id") {
                    cleaned = cleaned.replacingOccurrences(of: ".", with: "")
                }
            }
        }

        return Double(cleaned)
    }

    // MARK: - Smart Category Classifier

    private func inferCategory(merchant: String, items: [ReceiptItem], rawText: String) -> ExpenseCategory {
        let combined = (merchant + " " + items.map(\.name).joined(separator: " ") + " " + rawText).lowercased()

        let categoryKeywords: [(ExpenseCategory, [String])] = [
            (.groceries, [
                "supermarket", "grocery", "groceries", "market", "mart", "indomaret", "alfamart",
                "whole foods", "trader joe", "carrefour", "hypermart", "fruit", "sayur", "vegetable",
                "milk", "susu", "bread", "roti", "egg", "telur", "meat", "daging", "buncis", "apel",
                "banana", "produce", "snack", "chiki", "biscuit", "water", "aqua", "mineral water"
            ]),
            (.foodAndDining, [
                "restaurant", "cafe", "coffee", "starbucks", "kopi", "bakery", "burger", "pizza",
                "mcdonald", "kfc", "bistro", "diner", "eatery", "warung", "resto", "tea", "teh",
                "latte", "cappuccino", "espresso", "pasta", "sushi", "ramen", "noodle", "mie", "rice",
                "nasi", "steak", "cocktail", "bar", "kitchen", "grill", "bakso", "ayam", "beverage"
            ]),
            (.transportation, [
                "shell", "pertamina", "gas", "fuel", "bensin", "chevron", "bp", "parking", "parkir",
                "toll", "tol", "uber", "lyft", "grab", "gojek", "taxi", "taksi", "transit", "subway",
                "train", "kereta", "bus", "mrt", "lrt", "fuel", "spbu"
            ]),
            (.shopping, [
                "clothing", "apparel", "zara", "h&m", "uniqlo", "shoes", "sepatu", "baju", "store",
                "boutique", "electronics", "apple store", "gadget", "target", "walmart", "mall",
                "department", "retail", "fashion", "accessories", "bag", "tas"
            ]),
            (.entertainment, [
                "cinema", "movie", "bioskop", "xxi", "cgv", "theater", "theatre", "ticket", "tiket",
                "concert", "konser", "game", "arcade", "bowling", "netflix", "spotify", "museum", "amusement"
            ]),
            (.bills, [
                "electric", "electricity", "pln", "water", "pdam", "utility", "internet", "wifi",
                "indihome", "telkom", "telkomsel", "xl", "indosat", "phone", "mobile", "verizon",
                "at&t", "insurance", "asuransi", "bill", "tagihan"
            ]),
            (.health, [
                "pharmacy", "drugstore", "apotek", "apotik", "medicine", "obat", "clinic", "klinik",
                "hospital", "rumah sakit", "doctor", "dokter", "dental", "gigi", "optik", "optical",
                "vitamin", "cvs", "walgreens", "guardian", "watsons", "supplement"
            ]),
            (.travel, [
                "hotel", "flight", "airline", "garuda", "lion air", "airasia", "airbnb", "resort",
                "travel", "tour", "boarding pass", "booking", "agoda", "tiket.com", "traveloka"
            ])
        ]

        var categoryScores: [ExpenseCategory: Int] = [:]

        for (category, keywords) in categoryKeywords {
            var score = 0
            for kw in keywords {
                if merchant.lowercased().contains(kw) {
                    score += 5 // Merchant match is high confidence
                } else if combined.contains(kw) {
                    score += 1
                }
            }
            if score > 0 {
                categoryScores[category] = score
            }
        }

        if let best = categoryScores.max(by: { $0.value < $1.value }), best.value > 0 {
            return best.key
        }

        return .other
    }

    // MARK: - Optional Cloud Gemini Vision API

    private func analyzeWithGemini(image: UIImage, apiKey: String) async throws -> ScannedReceipt {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw ReceiptScanError.imageProcessingFailed
        }

        let base64String = imageData.base64EncodedString()
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent?key=\(apiKey)"

        guard let url = URL(string: urlString) else {
            throw ReceiptScanError.parsingFailed
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let prompt = """
        You are an expert receipt OCR and expense analyzer. Extract structured receipt details from this image.
        Return ONLY valid JSON matching this exact structure:
        {
          "merchant": "Merchant or Store Name",
          "date": "YYYY-MM-DD",
          "total": 0.0,
          "category": "Groceries" | "Food & Dining" | "Transportation" | "Shopping" | "Entertainment" | "Bills & Utilities" | "Health & Wellness" | "Travel" | "Other",
          "items": [
            {
              "name": "Item Description",
              "quantity": 1,
              "price": 0.0
            }
          ]
        }
        Do not include markdown code block formatting (```json). Output pure JSON.
        """

        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt],
                        [
                            "inline_data": [
                                "mime_type": "image/jpeg",
                                "data": base64String
                            ]
                        ]
                    ]
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw ReceiptScanError.parsingFailed
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let firstCandidate = candidates.first,
              let content = firstCandidate["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let text = parts.first?["text"] as? String else {
            throw ReceiptScanError.parsingFailed
        }

        // Clean out possible markdown fences
        var cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanedText.hasPrefix("```json") {
            cleanedText = String(cleanedText.dropFirst(7))
        }
        if cleanedText.hasPrefix("```") {
            cleanedText = String(cleanedText.dropFirst(3))
        }
        if cleanedText.hasSuffix("```") {
            cleanedText = String(cleanedText.dropLast(3))
        }
        cleanedText = cleanedText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let rawJsonData = cleanedText.data(using: .utf8),
              let parsedDict = try JSONSerialization.jsonObject(with: rawJsonData) as? [String: Any] else {
            throw ReceiptScanError.parsingFailed
        }

        let merchant = parsedDict["merchant"] as? String ?? "Receipt"
        let total = parsedDict["total"] as? Double ?? 0.0

        var date = Date()
        if let dateStr = parsedDict["date"] as? String {
            let df = DateFormatter()
            df.dateFormat = "yyyy-MM-dd"
            date = df.date(from: dateStr) ?? Date()
        }

        let categoryRaw = parsedDict["category"] as? String ?? "Other"
        let category = ExpenseCategory(rawValue: categoryRaw) ?? .other

        var items: [ReceiptItem] = []
        if let rawItems = parsedDict["items"] as? [[String: Any]] {
            for it in rawItems {
                let name = it["name"] as? String ?? "Item"
                let qty = it["quantity"] as? Int ?? 1
                let price = it["price"] as? Double ?? 0.0
                items.append(ReceiptItem(name: name, quantity: qty, price: price))
            }
        }

        return ScannedReceipt(
            merchantName: merchant,
            date: date,
            totalAmount: total,
            items: items,
            suggestedCategory: category,
            rawText: cleanedText,
            confidence: 0.98
        )
    }

    // MARK: - Sample Receipt Generation for Simulator & Testing

    /// Generates a realistic sample receipt image for instant testing in the Simulator
    static func generateSampleReceipt(
        storeName: String = "Artisan Cafe & Bakery",
        items: [(name: String, qty: Int, price: Double)] = [
            ("Iced Vanilla Latte", 1, 5.50),
            ("Almond Croissant", 2, 8.00),
            ("Avocado Toast", 1, 9.50)
        ]
    ) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 600))
        return renderer.image { ctx in
            // Background paper
            UIColor(white: 0.96, alpha: 1.0).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 400, height: 600))

            // Border
            UIColor(white: 0.85, alpha: 1.0).setStroke()
            ctx.stroke(CGRect(x: 10, y: 10, width: 380, height: 580))

            var y: CGFloat = 36

            // Header
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 20, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            let titleStr = NSString(string: storeName.uppercased())
            let titleSize = titleStr.size(withAttributes: titleAttr)
            titleStr.draw(at: CGPoint(x: (400 - titleSize.width) / 2, y: y), withAttributes: titleAttr)
            y += 28

            // Subtitle
            let subAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 11, weight: .regular),
                .foregroundColor: UIColor.darkGray
            ]
            let df = DateFormatter()
            df.dateFormat = "yyyy-MM-dd HH:mm"
            let metaStr = NSString(string: "DATE: \(df.string(from: Date()))  •  RECEIPT #84920")
            let metaSize = metaStr.size(withAttributes: subAttr)
            metaStr.draw(at: CGPoint(x: (400 - metaSize.width) / 2, y: y), withAttributes: subAttr)
            y += 24

            // Divider dashed line
            let divider = NSString(string: "----------------------------------------")
            let divSize = divider.size(withAttributes: subAttr)
            divider.draw(at: CGPoint(x: (400 - divSize.width) / 2, y: y), withAttributes: subAttr)
            y += 24

            // Items
            var total: Double = 0.0
            let bodyAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .medium),
                .foregroundColor: UIColor.black
            ]

            for item in items {
                total += item.price
                let itemLine = NSString(string: "\(item.qty)x \(item.name)")
                let priceLine = NSString(string: String(format: "$%.2f", item.price))

                itemLine.draw(at: CGPoint(x: 28, y: y), withAttributes: bodyAttr)
                let priceSize = priceLine.size(withAttributes: bodyAttr)
                priceLine.draw(at: CGPoint(x: 372 - priceSize.width, y: y), withAttributes: bodyAttr)
                y += 24
            }

            y += 12
            divider.draw(at: CGPoint(x: (400 - divSize.width) / 2, y: y), withAttributes: subAttr)
            y += 24

            // Total
            let totalAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 16, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            let totalLabel = NSString(string: "TOTAL")
            let totalVal = NSString(string: String(format: "$%.2f", total))
            totalLabel.draw(at: CGPoint(x: 28, y: y), withAttributes: totalAttr)
            let totalValSize = totalVal.size(withAttributes: totalAttr)
            totalVal.draw(at: CGPoint(x: 372 - totalValSize.width, y: y), withAttributes: totalAttr)
            y += 36

            // Footer
            let footer = NSString(string: "THANK YOU FOR YOUR VISIT!")
            let footerSize = footer.size(withAttributes: subAttr)
            footer.draw(at: CGPoint(x: (400 - footerSize.width) / 2, y: y), withAttributes: subAttr)
        }
    }
}

extension UIImage {
    var cgImageOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
