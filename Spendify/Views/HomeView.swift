//
//  HomeView.swift
//  Spendify
//
//  Created by Andi Naufal on 01/09/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var languageManager: LanguageManager
    @Query(sort: \Expense.date, order: .reverse) private var allExpenses: [Expense]

    @State private var selectedPeriod: TimePeriod = .month
    @State private var isShowingAddExpense: Bool = false
    @State private var isShowingReceiptScanner: Bool = false

    private var filteredExpenses: [Expense] {
        let now = Date()
        return allExpenses.filter { selectedPeriod.contains(date: $0.date, relativeTo: now) }
    }

    /// "All" appears only when some expenses fall outside this year and would otherwise be hidden.
    private var periods: [TimePeriod] {
        let now = Date()
        let hasOtherYears = allExpenses.contains { !TimePeriod.year.contains(date: $0.date, relativeTo: now) }
        return hasOtherYears ? [.week, .month, .year, .all] : [.week, .month, .year]
    }

    var body: some View {
        let expenses = filteredExpenses

        NavigationStack {
            List {
                Section {
                    SummaryCardView(
                        total: expenses.reduce(0) { $0 + $1.amount },
                        selectedPeriod: $selectedPeriod,
                        periods: periods
                    )
                }

                if expenses.isEmpty {
                    Section {
                        emptyState
                    }
                } else {
                    Section(languageManager.localized(.breakdown)) {
                        CategoryBreakdownView(expenses: expenses)
                    }

                    Section(languageManager.localized(.transactions)) {
                        ForEach(expenses) { expense in
                            ExpenseRowView(expense: expense)
                                .swipeActions(edge: .trailing) {
                                    Button(languageManager.localized(.delete), systemImage: "trash", role: .destructive) {
                                        deleteExpense(expense)
                                    }
                                    .tint(.red)
                                }
                        }
                    }
                }
            }
            .navigationTitle(languageManager.localized(.appTitle))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(languageManager.localized(.scanReceipt), systemImage: "doc.viewfinder") {
                        isShowingReceiptScanner = true
                    }
                }

                ToolbarSpacer(.fixed, placement: .primaryAction)

                ToolbarItem(placement: .primaryAction) {
                    Button(languageManager.localized(.newEntry), systemImage: "plus") {
                        isShowingAddExpense = true
                    }
                }
            }
            .sheet(isPresented: $isShowingAddExpense) {
                AddExpenseView(onSaved: showPeriod)
            }
            .sheet(isPresented: $isShowingReceiptScanner) {
                ReceiptScannerSheet(onReceiptSaved: showPeriod)
            }
            .onChange(of: periods) { _, newPeriods in
                if !newPeriods.contains(selectedPeriod) {
                    selectedPeriod = .year
                }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(languageManager.localized(.noTransactions), systemImage: "tray")
        } description: {
            Text(languageManager.localized(.noTransactionsSubtext))
        } actions: {
            Button(languageManager.localized(.newEntry)) {
                isShowingAddExpense = true
            }
            .buttonStyle(.bordered)
        }
    }

    /// Switches to a period that includes the date, so a newly saved expense is always visible.
    private func showPeriod(including date: Date) {
        guard !selectedPeriod.contains(date: date) else { return }
        selectedPeriod = [.month, .year].first { $0.contains(date: date) } ?? .all
    }

    private func deleteExpense(_ expense: Expense) {
        withAnimation {
            modelContext.delete(expense)
        }
        try? modelContext.save()
    }
}

#Preview {
    let container = try! ModelContainer(for: Expense.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let sampleExpenses = [
        Expense(amount: 45000, category: .foodAndDining, date: Date(), note: "Coffee & Pastry"),
        Expense(amount: 120000, category: .groceries, date: Date().addingTimeInterval(-86400), note: "Supermarket groceries"),
        Expense(amount: 25000, category: .transportation, date: Date().addingTimeInterval(-172800), note: "Train commute")
    ]
    for expense in sampleExpenses {
        container.mainContext.insert(expense)
    }

    return HomeView()
        .modelContainer(container)
        .environmentObject(LanguageManager())
        .environmentObject(CurrencyManager())
}
