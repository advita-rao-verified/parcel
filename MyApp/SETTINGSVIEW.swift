//
//  SETTINGSVIEW.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//



import SwiftUI

struct SettingsView: View {
    @ObservedObject private var appearance = ParcelAppearance.shared

    let onAppearance: () -> Void
    let onBudget: () -> Void
    let onTracking: () -> Void
    let onClose: () -> Void

    private var accent: Color {
        appearance.accent
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

            // MARK: - Header

            HStack {
                VStack(alignment: .leading, spacing: 9) {
                    Text("S E T T I N G S")
                        .font(.system(size: 19, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)

                    Capsule()
                        .fill(accent)
                        .frame(width: 105, height: 3)
                        .shadow(color: accent.opacity(0.6), radius: 8)
                }

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }

            Text("Personalize your Parcel experience.")
                .font(.system(size: 12))
                .foregroundStyle(.gray)

            // MARK: - Settings Options

            VStack(spacing: 10) {

                settingsRow(
                    icon: "paintpalette",
                    title: "Appearance",
                    subtitle: "Accent color & personalization",
                    action: onAppearance
                )

                settingsRow(
                    icon: "creditcard",
                    title: "Monthly Budget",
                    subtitle: "Spending limits & preferences",
                    action: onBudget
                )

                settingsRow(
                    icon: "bell",
                    title: "Notifications",
                    subtitle: "Coming soon",
                    action: nil
                )

                settingsRow(
                    icon: "shippingbox",
                    title: "Tracking API",
                    subtitle: "Ship24 connection & tracking preferences",
                    action: onTracking
                )
            }

            Spacer(minLength: 0)

            // MARK: - Footer

            HStack {
                Text("PARCEL")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(3)
                    .foregroundStyle(accent)

                Spacer()

                Text("VERSION 1.0")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.gray)
            }
        }
            .padding(20)
        }
        .frame(width: 410, height: 430)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .preferredColorScheme(.dark)
    }

    // MARK: - Reusable Settings Row

    private func settingsRow(
        icon: String,
        title: String,
        subtitle: String,
        action: (() -> Void)?
    ) -> some View {
        Button {
            action?()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundStyle(action == nil ? .gray : accent)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.gray)
                }

                Spacer()

                if action != nil {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.gray)
                }
            }
            .padding(15)
            .background(Color.white.opacity(0.065))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
    }
}
