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

    private var currencySymbol: String {
        currencyManager.currentCurrency.symbol
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 28) {
                        // Large Centered Minimalist Amount Input
                        VStack(spacing: 6) {
                            Text(languageManager.localized(.amount))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.secondary)
                                .tracking(1.5)

                            HStack(alignment: .center, spacing: 6) {
                                Text(currencySymbol)
                                    .font(.system(size: 40, weight: .light, design: .rounded))
                                    .foregroundStyle(.secondary)

                                TextField("0", text: $amountString)
                                    .keyboardType(.decimalPad)
                                    .font(.system(size: 52, weight: .semibold, design: .rounded))
                                    .multilineTextAlignment(.leading)
                                    .focused($focusedField, equals: .amount)
                                    .frame(minWidth: 80, alignment: .leading)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .onChange(of: amountString) { _, newValue in
                                        let filtered = newValue.filter { "0123456789.,".contains($0) }
                                        if filtered != newValue {
                                            amountString = filtered
                                        }
                                    }
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                focusedField = .amount
                            }
                        }
                        .padding(.top, 16)

                        // Minimalist Category Chips
                        VStack(alignment: .leading, spacing: 12) {
                            Text(languageManager.localized(.category))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.secondary)
                                .tracking(1.5)

                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                                ForEach(orderedCategories) { category in
                                    CategoryPill(
                                        category: category,
                                        title: category.localizedTitle(using: languageManager),
                                        isSelected: selectedCategory == category
                                    ) {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }

                        // Minimalist Details (Date & Note)
                        VStack(spacing: 0) {
                            DatePicker(
                                languageManager.localized(.date),
                                selection: $date,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .font(.system(size: 14))
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .simultaneousGesture(TapGesture().onEnded {
                                focusedField = nil
                            })

                            Divider()
                                .overlay(Color.primary.opacity(0.06))

                            HStack(spacing: 10) {
                                Image(systemName: "square.and.pencil")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary)

                                TextField(languageManager.localized(.noteOptional), text: $note)
                                    .font(.system(size: 14))
                                    .focused($focusedField, equals: .note)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        focusedField = nil
                                    }
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                focusedField = .note
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(.secondarySystemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                                )
                        )
                    }
                    .padding(.horizontal, 20)
                }
                .scrollDismissesKeyboard(.interactively)

                // Bottom Minimalist Action Button
                VStack {
                    Button {
                        saveExpense()
                    } label: {
                        Text(languageManager.localized(.addExpenseButton))
                            .font(.system(size: 15, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(isValid ? Color.primary : Color.primary.opacity(0.1))
                            .foregroundStyle(isValid ? Color(.systemBackground) : Color.secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .disabled(!isValid)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Color(.systemBackground))
            }
            .navigationTitle(languageManager.localized(.newEntry))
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
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingScanner = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 12, weight: .semibold))
                            Text(languageManager.localized(.scanReceiptButton))
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(Capsule())
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(languageManager.localized(.done)) {
                        focusedField = nil
                    }
                    .font(.system(size: 15, weight: .semibold))
                }
            }
            .sheet(isPresented: $isShowingScanner) {
                ReceiptScannerSheet(onReceiptRecognizedForManualEntry: { receipt in
                    applyScannedReceipt(receipt)
                })
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    focusedField = .amount
                }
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
        dismiss()
    }
}

private struct CategoryPill: View {
    let category: ExpenseCategory
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12))

                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? Color.primary : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.primary.opacity(isSelected ? 0 : 0.06), lineWidth: 1)
                    )
            )
            .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(for: Expense.self, inMemory: true)
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
