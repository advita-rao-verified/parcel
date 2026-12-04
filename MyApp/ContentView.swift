
import SwiftUI

// MARK: - Design

private enum ParcelStyle {
    static let pink = Color(red: 1, green: 0, blue: 0.478)
    static let background = Color.black
    static let card = Color(red: 0.075, green: 0.075, blue: 0.075)
    static let secondary = Color(white: 0.62)
}

// MARK: - Package Model

private struct ParcelPackage: Identifiable, Codable {
    var id = UUID()
    var store: String
    var price: Double
    var date: Date
    var trackingNumber: String
    var status: String
}

// MARK: - Dashboard

struct ContentView: View {
    @State private var packages: [ParcelPackage] = []
    @State private var monthlyBudget = 150.0

    @State private var showingAddPackage = false
    @State private var showingBudget = false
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
        }
        .frame(width: 500, height: 550)
        .background(ParcelStyle.background)
        .preferredColorScheme(.dark)
        .animation(
            .easeInOut(duration: 0.18),
            value: showingBudget
        )
        .sheet(isPresented: $showingAddPackage) {
            AddPackageSheet { newPackage in
                packages.append(newPackage)
                savePackages()
            }
        }
        .onAppear {
            loadData()
            showingAddPackage = false
            showingBudget = false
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
                    .fill(ParcelStyle.pink)
                    .frame(width: 145, height: 3)
                    .shadow(
                        color: ParcelStyle.pink.opacity(0.45),
                        radius: 7
                    )
            }

            Spacer()

            Button {
                showingBudget = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 19))
                    .foregroundStyle(ParcelStyle.pink)
            }
            .buttonStyle(.plain)
            .help("Edit monthly budget")
        }
    }

    // MARK: - Yearly Overview

    private var yearlyOverview: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 12) {
                Text("YOUR YEAR IN PACKAGES")
                    .font(.system(size: 12, weight: .medium))
                    .tracking(1.2)
                    .foregroundStyle(ParcelStyle.secondary)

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
                        .foregroundStyle(ParcelStyle.secondary)
                }
            }

            Spacer()

            Image(systemName: "shippingbox")
                .font(.system(size: 27, weight: .light))
                .foregroundStyle(ParcelStyle.pink)
                .frame(width: 65, height: 65)
                .background(
                    ParcelStyle.pink.opacity(0.09),
                    in: RoundedRectangle(cornerRadius: 17)
                )
        }
    }

    // MARK: - Statistics

    private var statistics: some View {
        HStack(spacing: 12) {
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
                    .foregroundStyle(ParcelStyle.pink)

                Spacer(minLength: 0)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(17)
            .frame(height: 145)
            .background(
                ParcelStyle.card,
                in: RoundedRectangle(cornerRadius: 17)
            )

            Button {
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
                                .fill(
                                    Color.white.opacity(0.16)
                                )

                            Capsule()
                                .fill(ParcelStyle.pink)
                                .frame(
                                    width: geometry.size.width
                                        * budgetProgress
                                )
                        }
                    }
                    .frame(height: 5)

                    Text(
                        "\(monthlySpending.formatted(.currency(code: "USD"))) used"
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(ParcelStyle.secondary)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(17)
                .frame(height: 145)
                .background(
                    ParcelStyle.card,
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
            .foregroundStyle(ParcelStyle.secondary)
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
                        .foregroundStyle(ParcelStyle.pink)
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
                        .foregroundStyle(ParcelStyle.pink)

                    Text("No deliveries yet")
                        .font(
                            .system(
                                size: 14,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(.white)

                    Text(
                        "Your packages will appear here."
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(ParcelStyle.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    ParcelStyle.card,
                    in: RoundedRectangle(cornerRadius: 17)
                )
            } else {
                ForEach(displayedPackages) { package in
                    packageRow(package)
                }
            }
        }
    }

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
                .foregroundStyle(ParcelStyle.pink)
                .frame(width: 44, height: 44)
                .background(
                    ParcelStyle.pink.opacity(0.09),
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
                    .foregroundStyle(ParcelStyle.secondary)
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
            ParcelStyle.card,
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
                    .fill(ParcelStyle.pink)
                    .frame(width: 6, height: 6)

                Text("\(packages.count) TOTAL PACKAGES")
                    .font(
                        .system(
                            size: 10,
                            weight: .medium
                        )
                    )
                    .tracking(1)
                    .foregroundStyle(ParcelStyle.secondary)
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
                .foregroundStyle(ParcelStyle.pink)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Persistence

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

// MARK: - Add Package Sheet

private struct AddPackageSheet: View {
    @Environment(\.dismiss) private var dismiss

    let onSave: (ParcelPackage) -> Void

    @State private var store = ""
    @State private var price = 0.0
    @State private var date = Date()
    @State private var trackingNumber = ""
    @State private var status = "Ordered"

    private let pink = ParcelStyle.pink

    private let statuses = [
        "Ordered",
        "In transit",
        "Out for delivery",
        "Delivered"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            // HEADER
            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    Text("ADD PACKAGE")
                        .font(.system(
                            size: 17,
                            weight: .medium,
                            design: .monospaced
                        ))
                        .tracking(3)
                        .foregroundStyle(.white)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(pink)
                        .frame(width: 125, height: 2)
                        .shadow(
                            color: pink.opacity(0.5),
                            radius: 6
                        )
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }

            Text("Track a new order and its spending.")
                .font(.system(size: 12))
                .foregroundStyle(ParcelStyle.secondary)

            VStack(alignment: .leading, spacing: 15) {

                fieldLabel("STORE")

                TextField("Where did you shop?", text: $store)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .padding(12)
                    .background(
                        ParcelStyle.card,
                        in: RoundedRectangle(cornerRadius: 10)
                    )

                fieldLabel("ORDER TOTAL")

                HStack(spacing: 7) {
                    Text("$")
                        .foregroundStyle(pink.opacity(0.8))

                    TextField(
                        "0.00",
                        value: $price,
                        format: .number
                    )
                    .textFieldStyle(.plain)
                }
                .font(.system(size: 13))
                .padding(12)
                .background(
                    ParcelStyle.card,
                    in: RoundedRectangle(cornerRadius: 10)
                )

                fieldLabel("ORDER DATE")

                DatePicker(
                    "",
                    selection: $date,
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .tint(pink)

                fieldLabel("TRACKING NUMBER")

                TextField(
                    "Optional",
                    text: $trackingNumber
                )
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .padding(12)
                .background(
                    ParcelStyle.card,
                    in: RoundedRectangle(cornerRadius: 10)
                )

                fieldLabel("DELIVERY STATUS")

                Picker("", selection: $status) {
                    ForEach(statuses, id: \.self) { item in
                        Text(item).tag(item)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .tint(pink)
            }

            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.gray)

                Spacer()

                Button {
                    let package = ParcelPackage(
                        store: store.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ),
                        price: max(0, price),
                        date: date,
                        trackingNumber: trackingNumber,
                        status: status
                    )

                    onSave(package)
                    dismiss()
                } label: {
                    HStack(spacing: 8) {
                        Text("SAVE PACKAGE")

                        Image(systemName: "arrow.up.right")
                    }
                    .font(.system(
                        size: 11,
                        weight: .semibold
                    ))
                    .tracking(1)
                    .foregroundStyle(pink)
                }
                .buttonStyle(.plain)
                .disabled(
                    store.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                    || !price.isFinite
                    || price < 0
                )
            }
            .padding(.top, 5)
        }
        .padding(28)
        .frame(width: 410)
        .background(Color.black)
        .preferredColorScheme(.dark)
    }

    private func fieldLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .medium))
            .tracking(1.5)
            .foregroundStyle(.gray)
    }
}


// MARK: - In-Popup Budget Editor

private struct BudgetEditor: View {
    @Binding var budget: Double

    let onSave: () -> Void
    let onCancel: () -> Void

    @State private var draftBudget = 150.0

    private let pink = ParcelStyle.pink

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            // Header
            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    Text("MONTHLY BUDGET")
                        .font(
                            .system(
                                size: 17,
                                weight: .medium,
                                design: .monospaced
                            )
                        )
                        .tracking(3)
                        .foregroundStyle(.white)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(pink)
                        .frame(width: 125, height: 2)
                        .shadow(
                            color: pink.opacity(0.5),
                            radius: 6
                        )
                }

                Spacer()

                Button {
                    onCancel()
                } label: {
                    Image(systemName: "xmark")
                        .font(
                            .system(
                                size: 13,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }

            // Description
            Text(
                "Set your monthly online shopping limit."
            )
            .font(.system(size: 13))
            .foregroundStyle(Color(white: 0.65))

            // Input
            VStack(alignment: .leading, spacing: 10) {
                Text("YOUR LIMIT")
                    .font(
                        .system(
                            size: 10,
                            weight: .medium
                        )
                    )
                    .tracking(1.5)
                    .foregroundStyle(.gray)

                HStack(spacing: 8) {
                    Text("$")
                        .foregroundStyle(
                            pink.opacity(0.75)
                        )

                    TextField(
                        "150",
                        value: $draftBudget,
                        format: .number
                    )
                    .textFieldStyle(.plain)
                    .foregroundStyle(.white)
                }
                .font(
                    .system(
                        size: 17,
                        weight: .regular
                    )
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    Color(white: 0.09),
                    in: RoundedRectangle(cornerRadius: 12)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            Color.white.opacity(0.12),
                            lineWidth: 1
                        )
                }
            }

            // Actions
            HStack {
                Button("Cancel") {
                    onCancel()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.gray)

                Spacer()

                Button {
                    budget = max(0, draftBudget)
                    onSave()
                } label: {
                    HStack(spacing: 9) {
                        Text("SAVE BUDGET")

                        Image(
                            systemName: "arrow.up.right"
                        )
                    }
                    .font(
                        .system(
                            size: 11,
                            weight: .semibold
                        )
                    )
                    .tracking(1)
                    .foregroundStyle(pink)
                }
                .buttonStyle(.plain)
                .disabled(
                    !draftBudget.isFinite
                    || draftBudget < 0
                )
            }
        }
        .padding(28)
        .frame(width: 410)
        .background(
            Color.black,
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    Color.white.opacity(0.08),
                    lineWidth: 1
                )
        }
        .preferredColorScheme(.dark)
        .onAppear {
            draftBudget = budget
        }
    }
}

