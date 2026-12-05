

import SwiftUI
// MARK: - Dashboard
struct ContentView: View {
    @ObservedObject private var appearance = ParcelAppearance.shared
    @State private var packages: [ParcelPackage] = []
    @State private var monthlyBudget = 150.0
    @State private var showingAddPackage = false
    @State private var showingBudget = false
    @State private var showingAppearance = false
    @State private var showingAll = false
    private let calendar = Calendar.current
    private var thisYear: Int {
        calendar.component(.year, from: .now)
    }
    private var yearlyPackages: [ParcelPackage] {
        packages.filter {
            calendar.component(.year, from: $0.date) == thisYear
        }
    }
    private var yearlySpending: Double {
        yearlyPackages.reduce(0) { $0 + $1.price }
    }
    private var monthlySpending: Double {
        packages.filter {
            calendar.isDate(
                $0.date,
                equalTo: .now,
                toGranularity: .month
            )
            && calendar.isDate(
                $0.date,
                equalTo: .now,
                toGranularity: .year
            )
        }
        .reduce(0) { $0 + $1.price }
    }
    private var budgetProgress: Double {
        guard monthlyBudget > 0 else { return 0 }
        return min(monthlySpending / monthlyBudget, 1)
    }
    private var sortedPackages: [ParcelPackage] {
        packages.sorted { $0.date > $1.date }
    }
    private var displayedPackages: [ParcelPackage] {
        showingAll
            ? sortedPackages
            : Array(sortedPackages.prefix(2))
    }
    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    yearlyOverview
                    Rectangle()
                        .fill(Color.white.opacity(0.15))
                        .frame(height: 1)
                    statistics
                    deliveries
                    footer
                }
                .padding(24)
            }
            // Budget editor lives INSIDE the popup.
            if showingBudget {
                Color.black.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showingBudget = false
                    }
                    .zIndex(1)
                BudgetEditor(
                    budget: $monthlyBudget,
                    onSave: {
                        UserDefaults.standard.set(
                            monthlyBudget,
                            forKey: "parcel.monthlyBudget"
                        )
                        showingBudget = false
                    },
                    onCancel: {
                        showingBudget = false
                    }
                )
                .transition(
                    .opacity.combined(
                        with: .scale(scale: 0.97)
                    )
                )
                .zIndex(2)
            }

            // Appearance editor stays inside the menu-bar popup.
