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
    var onSaved: ((Date) -> Void)?

    @State private var merchantText: String = ""
    @State private var amountString: String = ""
    @State private var selectedCategory: ExpenseCategory = .groceries
    @State private var date: Date = Date()
    @State private var note: String = ""
    @State private var items: [ReceiptItem] = []
    @State private var isInitialized: Bool = false

    private var parsedAmount: Double {
        AmountParser.value(of: amountString) ?? 0.0
    }

    private var isValid: Bool {
        parsedAmount > 0
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 16) {
                    if let image = receiptImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 72)
                            .clipShape(.rect(cornerRadius: 8))
                            .accessibilityHidden(true)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(languageManager.localized(.merchant))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        TextField(languageManager.localized(.merchant), text: $merchantText)
                            .font(.headline)
                    }
                }
            } footer: {
                Text("\(languageManager.localized(.scanConfidence)): \(scannedReceipt.confidence, format: .percent.precision(.fractionLength(0)))")
            }

            Section {
                AmountField(text: $amountString)
            } header: {
                Text(languageManager.localized(.amount))
            } footer: {
                if scannedReceipt.effectiveTotal <= 0 {
                    Text(languageManager.localized(.totalNotFound))
                }
            }

            Section {
                CategoryPicker(selection: $selectedCategory)

                DatePicker(
                    languageManager.localized(.date),
                    selection: $date,
                    displayedComponents: [.date, .hourAndMinute]
                )

                TextField(languageManager.localized(.noteOptional), text: $note, axis: .vertical)
                    .lineLimit(1...4)
            }

            Section(languageManager.localized(.recognizedItems)) {
                if items.isEmpty {
                    Text(languageManager.localized(.noItemsDetected))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach($items) { $item in
                        itemRow($item)
                    }
                }
            }

            if items.count > 1 {
                Section {
                    Button(languageManager.localized(.saveIndividualItems), systemImage: "square.stack") {
                        saveIndividualItems()
                    }
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(languageManager.localized(.reviewScannedReceipt))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(languageManager.localized(.cancel), role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(languageManager.localized(.save)) {
                    saveCombinedExpense()
                }
                .disabled(!isValid)
            }
        }
        .onAppear {
            initializeForm()
        }
    }

    private func itemRow(_ item: Binding<ReceiptItem>) -> some View {
        let value = item.wrappedValue

        return Button {
            item.wrappedValue.isSelected.toggle()
            recalculateTotalIfSelectedOnly()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: value.isSelected ? "checkmark.circle.fill" : "circle")
                    .imageScale(.large)
                    .foregroundStyle(value.isSelected ? .primary : .secondary)
                    .accessibilityHidden(true)

                Text(value.quantity > 1 ? "\(value.quantity) × \(value.name)" : value.name)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(currencyManager.format(value.price))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(value.isSelected ? .isSelected : [])
    }

    private func initializeForm() {
        guard !isInitialized else { return }
        isInitialized = true
        merchantText = scannedReceipt.merchantName
        selectedCategory = scannedReceipt.suggestedCategory
        date = scannedReceipt.date
        items = scannedReceipt.items

        let total = scannedReceipt.effectiveTotal
        if total > 0 {
            amountString = AmountParser.text(for: total)
        }

        if !items.isEmpty {
            let itemSummary = items.map { "\($0.name) (\(currencyManager.format($0.price)))" }.joined(separator: ", ")
            note = "\(merchantText): \(itemSummary)"
        } else if !merchantText.isEmpty && merchantText != "Receipt" {
            note = merchantText
        }
    }

    private func recalculateTotalIfSelectedOnly() {
        // Take away only what was deselected, so tax and service stay in the total.
        let deselected = items.filter { !$0.isSelected }.reduce(0) { $0 + $1.price }
        let total = deselected == 0 ? scannedReceipt.effectiveTotal : max(scannedReceipt.effectiveTotal - deselected, 0)
        amountString = total > 0 ? AmountParser.text(for: total) : ""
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
        try? modelContext.save()
        onSaved?(date)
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

        try? modelContext.save()
        onSaved?(date)
        dismiss()
    }
}
