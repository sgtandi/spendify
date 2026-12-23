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
    func scanReceipt(from images: [UIImage]) async throws -> ScannedReceipt {
        var pages: [UIImage] = []
        for image in images { pages.append(await Self.limitingSize(of: image)) }

        if UserDefaults.standard.bool(forKey: Self.geminiConsentKey),
           let apiKey = UserDefaults.standard.string(forKey: "gemini_api_key")?.trimmingCharacters(in: .whitespacesAndNewlines),
           !apiKey.isEmpty {
            do {
                return try await analyzeWithGemini(images: pages, apiKey: apiKey)
            } catch {
                print("Gemini API call failed, falling back to on-device Vision: \(error.localizedDescription)")
            }
        }

        return try await readOnDevice(pages)
    }

    private func readOnDevice(_ images: [UIImage]) async throws -> ScannedReceipt {
        let pages = images.compactMap { image in
            image.cgImage.map { ReceiptTextReader.Page(image: $0, orientation: image.cgImageOrientation) }
        }
        guard !pages.isEmpty else { throw ReceiptScanError.imageProcessingFailed }
        return try await ReceiptTextReader.read(pages)
    }

    /// Very large photos use a lot of memory without making the text easier to read.
    private static func limitingSize(of image: UIImage) async -> UIImage {
        let size = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        let longest = max(size.width, size.height)
        guard longest > 4000 else { return image }
        let ratio = 4000 / longest
        return await image.byPreparingThumbnail(ofSize: CGSize(width: size.width * ratio, height: size.height * ratio)) ?? image
    }

    // MARK: - Optional Cloud Gemini Vision API

    private func analyzeWithGemini(images: [UIImage], apiKey: String) async throws -> ScannedReceipt {
        let imageParts = images.compactMap { $0.jpegData(compressionQuality: 0.8) }.map { data in
            ["inline_data": ["mime_type": "image/jpeg", "data": data.base64EncodedString()]]
        }
        guard !imageParts.isEmpty else { throw ReceiptScanError.imageProcessingFailed }

        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent?key=\(apiKey)"

        guard let url = URL(string: urlString) else {
            throw ReceiptScanError.parsingFailed
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 25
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
                    "parts": [["text": prompt] as [String: Any]] + imageParts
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

        let date = (parsedDict["date"] as? String).flatMap { ReceiptDateParser.date(in: $0) } ?? Date()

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

        // Read it on the device instead when the answer has nothing to save.
        guard total > 0 || items.contains(where: { $0.price > 0 }) else {
            throw ReceiptScanError.parsingFailed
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
