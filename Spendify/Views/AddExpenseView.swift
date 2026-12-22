//
//  AddExpenseView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var languageManager: LanguageManager
    @EnvironmentObject private var currencyManager: CurrencyManager

    enum Field: Hashable {
        case amount
        case note
    }

    @State private var amountString: String = ""
    @State private var selectedCategory: ExpenseCategory = .foodAndDining
    @State private var date: Date = Date()
    @State private var note: String = ""
    @State private var isShowingScanner: Bool = false
    @FocusState private var focusedField: Field?

    private var orderedCategories: [ExpenseCategory] {
        let savedPockets = UserDefaults.standard.stringArray(forKey: "primary_pockets") ?? []
        let primarySet = Set(savedPockets.compactMap { ExpenseCategory(rawValue: $0) })
        let primaryList = ExpenseCategory.allCases.filter { primarySet.contains($0) }
        let otherList = ExpenseCategory.allCases.filter { !primarySet.contains($0) }
        return primaryList.isEmpty ? ExpenseCategory.allCases : (primaryList + otherList)
    }

    private var isValid: Bool {
        guard let amount = Double(amountString.replacingOccurrences(of: ",", with: ".")), amount > 0 else {
            return false
        }
        return true
    }

    private var parsedAmount: Double {
        Double(amountString.replacingOccurrences(of: ",", with: ".")) ?? 0.0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(languageManager.localized(.amount)) {
                    AmountField(text: $amountString)
                        .focused($focusedField, equals: .amount)
                }

                Section {
                    CategoryPicker(selection: $selectedCategory, categories: orderedCategories)

                    DatePicker(
                        languageManager.localized(.date),
                        selection: $date,
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    TextField(languageManager.localized(.noteOptional), text: $note, axis: .vertical)
                        .lineLimit(1...4)
                        .focused($focusedField, equals: .note)
                }

                Section {
                    Button(languageManager.localized(.scanReceipt), systemImage: "doc.viewfinder") {
                        focusedField = nil
                        isShowingScanner = true
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(languageManager.localized(.newEntry))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageManager.localized(.cancel), role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(languageManager.localized(.save)) {
                        saveExpense()
                    }
                    .disabled(!isValid)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(languageManager.localized(.done)) {
                        focusedField = nil
                    }
                }
            }
            .sheet(isPresented: $isShowingScanner) {
                ReceiptScannerSheet(onReceiptRecognizedForManualEntry: { receipt in
                    applyScannedReceipt(receipt)
                })
            }
            .onAppear {
                focusedField = .amount
            }
        }
    }

    private func applyScannedReceipt(_ receipt: ScannedReceipt) {
        let total = receipt.effectiveTotal
        if total > 0 {
            amountString = String(format: "%.2f", total)
        }
        selectedCategory = receipt.suggestedCategory
        date = receipt.date
        if !receipt.items.isEmpty {
            let summary = receipt.items.map { "\($0.name) (\($0.formattedPrice))" }.joined(separator: ", ")
            note = "\(receipt.merchantName): \(summary)"
        } else if !receipt.merchantName.isEmpty && receipt.merchantName != "Receipt" {
            note = receipt.merchantName
        }
        focusedField = nil
    }

    private func saveExpense() {
        guard isValid else { return }
        let expense = Expense(
            amount: parsedAmount,
            category: selectedCategory,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        modelContext.insert(expense)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(for: Expense.self, inMemory: true)
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
