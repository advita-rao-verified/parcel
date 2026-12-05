//
//  AddPackageView.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//


import SwiftUI

struct AddPackageSheet: View {

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var appearance = ParcelAppearance.shared

    let onSave: (ParcelPackage) -> Void

    @State private var store = ""
    @State private var price = 0.0
    @State private var date = Date()
    @State private var trackingNumber = ""
    @State private var status = "Ordered"

    private let statuses = [
        "Ordered",
        "In transit",
        "Out for delivery",
        "Delivered"
    ]

    private var accent: Color {
        appearance.accent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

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
                        .fill(accent)
                        .frame(width: 125, height: 2)
                        .shadow(
                            color: accent.opacity(0.5),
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
                .foregroundStyle(ParcelTheme.secondary)

            VStack(alignment: .leading, spacing: 15) {

                fieldLabel("STORE")

                TextField("Where did you shop?", text: $store)
                    .foregroundStyle(.white)
                        .tint(accent)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .padding(12)
                    .background(
                        ParcelTheme.card,
                        in: RoundedRectangle(cornerRadius: 10)
                    )

                fieldLabel("ORDER TOTAL")

                HStack(spacing: 7) {
                    Text("$")
                        .foregroundStyle(accent.opacity(0.8))

                    TextField(
                        "0.00",
                        value: $price,
                        format: .number
                        
                    )
                    .textFieldStyle(.plain)
                    .foregroundStyle(.white)
                    .tint(accent)
                }
                .font(.system(size: 13))
                .padding(12)
                .background(
                    ParcelTheme.card,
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
                .tint(accent)

                fieldLabel("TRACKING NUMBER")

                TextField(
                    "Optional",
                    text: $trackingNumber
                )
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .padding(12)
                .background(
                    ParcelTheme.card,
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
                .tint(accent)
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
                    .foregroundStyle(accent)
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
            .environment(\.colorScheme, .dark)
    }
}
