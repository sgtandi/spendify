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
    @State private var isShowingOnboardingFlow: Bool = false

    private var now: Date { Date() }

    private var weekTotal: Double {
        allExpenses
            .filter { TimePeriod.week.contains(date: $0.date, relativeTo: now) }
            .reduce(0) { $0 + $1.amount }
    }

    private var monthTotal: Double {
        allExpenses
            .filter { TimePeriod.month.contains(date: $0.date, relativeTo: now) }
            .reduce(0) { $0 + $1.amount }
    }

    private var yearTotal: Double {
        allExpenses
            .filter { TimePeriod.year.contains(date: $0.date, relativeTo: now) }
            .reduce(0) { $0 + $1.amount }
    }

    private var filteredExpenses: [Expense] {
        allExpenses.filter { selectedPeriod.contains(date: $0.date, relativeTo: now) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Minimalist Summary Hero & Timeframe Glance
                    SummaryCardView(
                        weekTotal: weekTotal,
                        monthTotal: monthTotal,
                        yearTotal: yearTotal,
                        selectedPeriod: $selectedPeriod
                    )

                    // Minimalist Category Breakdown
                    CategoryBreakdownView(expenses: filteredExpenses)

                    // Transactions Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(languageManager.localized(.transactions))
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.secondary)
                                .tracking(1)
                                .textCase(.uppercase)

                            Spacer()

                            Text("\(filteredExpenses.count) \(languageManager.localized(.entries))")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }

                        if filteredExpenses.isEmpty {
                            EmptyStateView(
                                isShowingAddExpense: $isShowingAddExpense,
                                isShowingReceiptScanner: $isShowingReceiptScanner
                            )
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(filteredExpenses) { expense in
                                    ExpenseRowView(expense: expense)
                                        .padding(.vertical, 8)
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                deleteExpense(expense)
                                            } label: {
                                                Label(languageManager.localized(.delete), systemImage: "trash")
                                            }
                                        }

                                    if expense.id != filteredExpenses.last?.id {
                                        Divider()
                                            .overlay(Color.primary.opacity(0.06))
                                            .padding(.leading, 54)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                                    )
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle(languageManager.localized(.appTitle))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isShowingOnboardingFlow = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 11, weight: .semibold))
                            Text("Onboarding")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(Color(.secondarySystemBackground))
                        )
                    }
                }

                ToolbarItemGroup(placement: .primaryAction) {
                    HStack(spacing: 8) {
                        Button {
                            isShowingReceiptScanner = true
                        } label: {
                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.primary)
                                .padding(8)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
                        }

                        Button {
                            isShowingAddExpense = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color(.systemBackground))
                                .padding(8)
                                .background(Color.primary)
                                .clipShape(Circle())
                        }
                    }
                }
            }
            .sheet(isPresented: $isShowingAddExpense) {
                AddExpenseView()
            }
            .sheet(isPresented: $isShowingReceiptScanner) {
                ReceiptScannerSheet()
            }
            .fullScreenCover(isPresented: $isShowingOnboardingFlow) {
                OnboardingView {
                    isShowingOnboardingFlow = false
                }
            }
        }
    }

    private func deleteExpense(_ expense: Expense) {
        withAnimation {
            modelContext.delete(expense)
        }
    }
}

private struct EmptyStateView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @Binding var isShowingAddExpense: Bool
    @Binding var isShowingReceiptScanner: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(.secondary)

            VStack(spacing: 4) {
                Text(languageManager.localized(.noTransactions))
                    .font(.system(size: 15, weight: .medium))

                Text(languageManager.localized(.noTransactionsSubtext))
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 12) {
                Button {
                    isShowingReceiptScanner = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 13))
                        Text(languageManager.localized(.scanReceipt))
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.primary)
                    .foregroundStyle(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                Button {
                    isShowingAddExpense = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))
                        Text(languageManager.localized(.newEntry))
                            .font(.system(size: 13, weight: .medium))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.tertiarySystemBackground))
                    .foregroundStyle(.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                )
        )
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
