//
//  ReceiptReviewView.swift
//  Spendify
//
//  Created by Andi Naufal on 05/09/26.
//

import SwiftUI
import SwiftData

struct ReceiptReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager

    @State var scannedReceipt: ScannedReceipt
    let receiptImage: UIImage?
    var onSaved: (() -> Void)?

    @State private var merchantText: String = ""
    @State private var amountString: String = ""
    @State private var selectedCategory: ExpenseCategory = .groceries
    @State private var date: Date = Date()
    @State private var note: String = ""
    @State private var items: [ReceiptItem] = []

    private var currencySymbol: String {
        currencyManager.currentCurrency.symbol
    }

    private var parsedAmount: Double {
        Double(amountString.replacingOccurrences(of: ",", with: ".")) ?? 0.0
    }

    private var selectedItemsTotal: Double {
        items.filter { $0.isSelected }.reduce(0) { $0 + $1.price }
    }

    private var isValid: Bool {
        parsedAmount > 0 || selectedItemsTotal > 0
    }

    var body: some View {
        ScrollView {
                VStack(spacing: 24) {
                    // Receipt Image Thumbnail & Merchant Card
                    HStack(spacing: 16) {
                        if let image = receiptImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 64, height: 84)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text(languageManager.localized(.merchant))
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.secondary)
                                .tracking(1.2)

                            TextField(languageManager.localized(.merchant), text: $merchantText)
                                .font(.system(size: 17, weight: .semibold))
                                .textFieldStyle(.plain)

                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)

                                Text("\(Int(scannedReceipt.confidence * 100))% AI Confidence")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )

                    // Total Amount Card
                    VStack(spacing: 6) {
                        Text(languageManager.localized(.amount))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                            .tracking(1.5)

                        HStack(alignment: .center, spacing: 6) {
                            Text(currencySymbol)
                                .font(.system(size: 34, weight: .light, design: .rounded))
                                .foregroundStyle(.secondary)

                            TextField("0", text: $amountString)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 44, weight: .semibold, design: .rounded))
                                .multilineTextAlignment(.leading)
                                .frame(minWidth: 80, alignment: .leading)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                    }

                    // Category Selection Chips
                    VStack(alignment: .leading, spacing: 12) {
                        Text(languageManager.localized(.category))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                            .tracking(1.5)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                            ForEach(ExpenseCategory.allCases) { cat in
                                Button {
                                    selectedCategory = cat
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: cat.icon)
                                            .font(.system(size: 12))

                                        Text(cat.localizedTitle(using: languageManager))
                                            .font(.system(size: 11, weight: selectedCategory == cat ? .semibold : .regular))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(selectedCategory == cat ? Color.primary : Color(.secondarySystemBackground))
                                    )
                                    .foregroundStyle(selectedCategory == cat ? Color(.systemBackground) : Color.primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Date & Optional Note
                    VStack(spacing: 0) {
                        DatePicker(
                            languageManager.localized(.date),
                            selection: $date,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .font(.system(size: 14))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)

                        Divider()
                            .overlay(Color.primary.opacity(0.06))

                        HStack(spacing: 10) {
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)

                            TextField(languageManager.localized(.noteOptional), text: $note)
                                .font(.system(size: 14))
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )

                    // Detected Line Items Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(languageManager.localized(.recognizedItems))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.secondary)
                                .tracking(1.5)

                            Spacer()

                            if !items.isEmpty {
                                Text("\(items.count) \(languageManager.localized(.itemsCount))")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if items.isEmpty {
                            HStack(spacing: 10) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary)
                                Text(languageManager.localized(.noItemsDetected))
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                            )
                        } else {
                            VStack(spacing: 0) {
                                ForEach($items) { $item in
                                    HStack(spacing: 12) {
                                        Button {
                                            item.isSelected.toggle()
                                            recalculateTotalIfSelectedOnly()
                                        } label: {
                                            Image(systemName: item.isSelected ? "checkmark.circle.fill" : "circle")
                                                .font(.system(size: 18))
                                                .foregroundStyle(item.isSelected ? Color.primary : Color.secondary)
                                        }
                                        .buttonStyle(.plain)

                                        VStack(alignment: .leading, spacing: 2) {
                                            HStack(spacing: 4) {
                                                if item.quantity > 1 {
                                                    Text("\(item.quantity)x")
                                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                                        .foregroundStyle(.secondary)
                                                }
                                                Text(item.name)
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundStyle(item.isSelected ? Color.primary : Color.secondary)
                                            }
                                        }

                                        Spacer()

                                        Text(item.formattedPrice)
                                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                                            .foregroundStyle(item.isSelected ? Color.primary : Color.secondary)
                                    }
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 16)

                                    if item.id != items.last?.id {
                                        Divider()
                                            .overlay(Color.primary.opacity(0.06))
                                            .padding(.leading, 46)
                                    }
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                            )
                        }
                    }

                    // Save Buttons
                    VStack(spacing: 12) {
                        // Button 1: Save as single combined expense
                        Button {
                            saveCombinedExpense()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 16))
                                Text(languageManager.localized(.saveCombinedExpense))
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(isValid ? Color.primary : Color.primary.opacity(0.1))
                            .foregroundStyle(isValid ? Color(.systemBackground) : Color.secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .disabled(!isValid)

                        // Button 2: Save individual items as separate expenses (if multiple items exist)
                        if items.count > 1 {
                            Button {
                                saveIndividualItems()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.stack.3d.up.fill")
                                        .font(.system(size: 14))
                                    Text(languageManager.localized(.saveIndividualItems))
                                        .font(.system(size: 14, weight: .medium))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(.secondarySystemBackground))
                                .foregroundStyle(.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                                )
                            }
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle(languageManager.localized(.reviewScannedReceipt))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.primary)
                            .padding(8)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(Circle())
                    }
                }
            }
            .onAppear {
                initializeForm()
            }
        }

    private func initializeForm() {
        merchantText = scannedReceipt.merchantName
        selectedCategory = scannedReceipt.suggestedCategory
        date = scannedReceipt.date
        items = scannedReceipt.items

        let total = scannedReceipt.effectiveTotal
        if total > 0 {
            amountString = String(format: "%.2f", total)
        }

        if !items.isEmpty {
            let itemSummary = items.map { "\($0.name) (\($0.formattedPrice))" }.joined(separator: ", ")
            note = "\(merchantText): \(itemSummary)"
        } else if !merchantText.isEmpty && merchantText != "Receipt" {
            note = merchantText
        }
    }

    private func recalculateTotalIfSelectedOnly() {
        let total = selectedItemsTotal
        if total > 0 {
            amountString = String(format: "%.2f", total)
        }
    }

    private func saveCombinedExpense() {
        guard isValid else { return }

        let expense = Expense(
            amount: parsedAmount,
            category: selectedCategory,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        modelContext.insert(expense)
        onSaved?()
        dismiss()
    }

    private func saveIndividualItems() {
        let selected = items.filter { $0.isSelected && $0.price > 0 }
        guard !selected.isEmpty else {
            saveCombinedExpense()
            return
        }

        for item in selected {
            let itemNote = merchantText.isEmpty ? item.name : "\(merchantText) - \(item.name)"
            let expense = Expense(
                amount: item.price,
                category: selectedCategory,
                date: date,
                note: itemNote
            )
            modelContext.insert(expense)
        }

        onSaved?()
        dismiss()
    }
}
