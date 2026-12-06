
import SwiftUI

// MARK: - Parcel Dashboard

struct ContentView: View {

    @ObservedObject private var appearance = ParcelAppearance.shared

    @State private var packages: [ParcelPackage] = []
    @State private var monthlyBudget = 150.0
    @State private var showingSettings = false
    @State private var showingTracking = false
    @State private var showingAddPackage = false
    @State private var showingBudget = false
    @State private var showingAppearance = false
    @State private var showingAll = false

    private let calendar = Calendar.current

    // MARK: - Calculations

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
        packages
            .filter {
                calendar.isDate(
                    $0.date,
                    equalTo: .now,
                    toGranularity: .month
                ) &&
                calendar.isDate(
                    $0.date,
                    equalTo: .now,
                    toGranularity: .year
                )
            }
            .reduce(0) { $0 + $1.price }
    }

    private var budgetProgress: Double {
        guard monthlyBudget > 0 else { return 0 }
        return min(max(monthlySpending / monthlyBudget, 0), 1)
    }

    private var sortedPackages: [ParcelPackage] {
        packages.sorted { $0.date > $1.date }
    }

    private var displayedPackages: [ParcelPackage] {
        showingAll
            ? sortedPackages
            : Array(sortedPackages.prefix(2))
    }

    // MARK: - Main View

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
                    
                    ParcelGlobeView()

                    deliveries

                    footer
                }
                .padding(24)
            }

            // MARK: Budget Overlay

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

            // MARK: Appearance Overlay

            if showingAppearance {
                Color.black.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showingAppearance = false
                    }
                    .zIndex(3)

                VStack(alignment: .trailing, spacing: 0) {

                    Button {
                        showingAppearance = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .padding(14)

                    AppearanceSettingsView()
                }
                .background(ParcelTheme.background)
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
                .transition(
                    .opacity.combined(
                        with: .scale(scale: 0.97)
                    )
                )
                
                .zIndex(4)
            }

            // MARK: - Settings Overlay

            if showingSettings {
                Color.black.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showingSettings = false
                    }
                    .zIndex(5)

                SettingsView(
                    onAppearance: {
                        showingSettings = false
                        showingAppearance = true
                    },
                    onBudget: {
                        showingSettings = false
                        showingBudget = true
                    },
                    onTracking: {
                        showingSettings = false
                        showingTracking = true
                    },
                    onClose: {
                        showingSettings = false
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .transition(
                    .opacity.combined(with: .scale(scale: 0.97))
                )
                .zIndex(6)
            }

            // MARK: - Tracking API Overlay

            if showingTracking {
                Color.black.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showingTracking = false
                    }
                    .zIndex(7)

                VStack(alignment: .trailing, spacing: 0) {
                    Button {
                        showingTracking = false
                        showingSettings = true
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .padding(14)

                    TrackingSettingsView()
                }
                .background(ParcelTheme.background)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .transition(
                    .opacity.combined(with: .scale(scale: 0.97))
                )
                .zIndex(8)
            }
        }
        .frame(width: 500, height: 550)

        .background(ParcelTheme.background)
        .preferredColorScheme(.dark)
        .animation(
            .easeInOut(duration: 0.18),
            value: showingBudget
        )
        .animation(
            .easeInOut(duration: 0.18),
            value: showingAppearance
        )
        .sheet(isPresented: $showingAddPackage) {
            AddPackageSheet { newPackage in
                packages.append(newPackage)
                savePackages()
            }
        }
        .onAppear {
            loadData()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {

            VStack(alignment: .leading, spacing: 12) {

                Text("PARCEL")
                    .font(
                        .system(
                            size: 19,
                            weight: .medium,
                            design: .monospaced
                        )
                    )
                    .tracking(6)
                    .foregroundStyle(.white)

                RoundedRectangle(cornerRadius: 2)
                    .fill(appearance.accent)
                    .frame(width: 145, height: 3)
                    .shadow(
                        color: appearance.accent.opacity(0.45),
                        radius: 7
                    )
            }

            Spacer()

            Button {
                showingBudget = false
                showingAppearance = false
                showingTracking = false
                showingSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 19))
                    .foregroundStyle(appearance.accent)
            }
            .buttonStyle(.plain)
            .help("Settings")
        }
    }

    // MARK: - Yearly Overview

    private var yearlyOverview: some View {
        HStack(alignment: .center) {

            VStack(alignment: .leading, spacing: 12) {

                Text("YOUR YEAR IN PACKAGES")
                    .font(.system(size: 12, weight: .medium))
                    .tracking(1.2)
                    .foregroundStyle(ParcelTheme.secondary)

                HStack(
                    alignment: .firstTextBaseline,
                    spacing: 12
                ) {

                    Text("\(yearlyPackages.count)")
                        .font(
                            .system(
                                size: 49,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())

                    Text("packages in \(thisYear)")
                        .font(.system(size: 13))
                        .foregroundStyle(ParcelTheme.secondary)
                }
            }

            Spacer()

            Image(systemName: "shippingbox")
                .font(
                    .system(
                        size: 27,
                        weight: .light
                    )
                )
                .foregroundStyle(appearance.accent)
                .frame(width: 65, height: 65)
                .background(
                    appearance.accent.opacity(0.09),
                    in: RoundedRectangle(cornerRadius: 17)
                )
        }
    }

    // MARK: - Statistics

    private var statistics: some View {
        HStack(spacing: 12) {

            // Total Spent

            VStack(alignment: .leading, spacing: 15) {

                statLabel("TOTAL SPENT")

                Text(
                    yearlySpending,
                    format: .currency(code: "USD")
                )
                .font(.system(size: 29, weight: .semibold))
                .minimumScaleFactor(0.65)
                .lineLimit(1)
                .foregroundStyle(.white)

                Text("This year")
                    .font(.system(size: 12))
                    .foregroundStyle(appearance.accent)

                Spacer(minLength: 0)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(17)
            .frame(height: 145)
            .background(
                ParcelTheme.card,
                in: RoundedRectangle(cornerRadius: 17)
            )

            // Monthly Budget

            Button {
                showingAppearance = false
                showingBudget = true
            } label: {

                VStack(alignment: .leading, spacing: 15) {

                    statLabel("MONTHLY BUDGET")

                    Text(
                        monthlyBudget,
                        format: .currency(code: "USD")
                    )
                    .font(
                        .system(
                            size: 29,
                            weight: .semibold
                        )
                    )
                    .minimumScaleFactor(0.65)
                    .lineLimit(1)
                    .foregroundStyle(.white)

                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.16))

                            Capsule()
                                .fill(appearance.accent)
                                .frame(
                                    width: geometry.size.width * budgetProgress
                                )
                        }
                    }
                    .frame(height: 5)


                    Text(
                        "\(monthlySpending.formatted(.currency(code: "USD"))) used"
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(ParcelTheme.secondary)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(17)
                .frame(height: 145)
                .background(
                    ParcelTheme.card,
                    in: RoundedRectangle(cornerRadius: 17)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func statLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .medium))
            .tracking(1)
            .foregroundStyle(ParcelTheme.secondary)
    }

    // MARK: - Deliveries

    private var deliveries: some View {
        VStack(alignment: .leading, spacing: 17) {

            HStack {

                Text("Your deliveries")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white)

                Spacer()

                if packages.count > 2 {
                    Button {
                        showingAll.toggle()
                    } label: {
                        Text(
                            showingAll
                                ? "Show less"
                                : "View all ↗"
                        )
                        .font(.system(size: 12))
                        .foregroundStyle(appearance.accent)
                    }
                    .buttonStyle(.plain)
                }
            }

            if packages.isEmpty {

                VStack(spacing: 11) {

                    Image(systemName: "shippingbox")
                        .font(
                            .system(
                                size: 25,
                                weight: .ultraLight
                            )
                        )
                        .foregroundStyle(appearance.accent)

                    Text("No deliveries yet")
                        .font(
                            .system(
                                size: 14,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(.white)

                    Text("Your packages will appear here.")
                        .font(.system(size: 12))
                        .foregroundStyle(ParcelTheme.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    ParcelTheme.card,
                    in: RoundedRectangle(cornerRadius: 17)
                )

            } else {

                ForEach(displayedPackages) { package in
                    packageRow(package)
                }
            }
        }
    }

    // MARK: - Package Row

    private func packageRow(
        _ package: ParcelPackage
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: "shippingbox")
                .font(
                    .system(
                        size: 19,
                        weight: .light
                    )
                )
                .foregroundStyle(appearance.accent)
                .frame(width: 44, height: 44)
                .background(
                    appearance.accent.opacity(0.09),
                    in: RoundedRectangle(cornerRadius: 12)
                )

            VStack(alignment: .leading, spacing: 6) {

                Text(package.store)
                    .font(
                        .system(
                            size: 15,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(package.status)
                    .font(.system(size: 12))
                    .foregroundStyle(ParcelTheme.secondary)
            }

            Spacer()

            Text(
                package.price,
                format: .currency(code: "USD")
            )
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(.white)
        }
        .padding(15)
        .background(
            ParcelTheme.card,
            in: RoundedRectangle(cornerRadius: 17)
        )
        .contextMenu {
            Button(
                "Delete package",
                role: .destructive
            ) {
                packages.removeAll {
                    $0.id == package.id
                }
                savePackages()
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {

            HStack(spacing: 7) {

                Circle()
                    .fill(appearance.accent)
                    .frame(width: 6, height: 6)

                Text("\(packages.count) TOTAL PACKAGES")
                    .font(
                        .system(
                            size: 10,
                            weight: .medium
                        )
                    )
                    .tracking(1)
                    .foregroundStyle(ParcelTheme.secondary)
            }

            Spacer()

            Button {
                showingAddPackage = true
            } label: {

                HStack(spacing: 7) {

                    Image(systemName: "plus")

                    Text("ADD PACKAGE")
                }
                .font(
                    .system(
                        size: 11,
                        weight: .semibold
                    )
                )
                .tracking(0.5)
                .foregroundStyle(appearance.accent)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Data Persistence

    private func savePackages() {
        guard let data = try? JSONEncoder().encode(packages) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: "parcel.packages"
        )
    }

    private func loadData() {

        if let data = UserDefaults.standard.data(
            forKey: "parcel.packages"
        ),
        let saved = try? JSONDecoder().decode(
            [ParcelPackage].self,
            from: data
        ) {
            packages = saved
        }

        if UserDefaults.standard.object(
            forKey: "parcel.monthlyBudget"
        ) != nil {
            monthlyBudget = UserDefaults.standard.double(
                forKey: "parcel.monthlyBudget"
            )
        }
    }
}


