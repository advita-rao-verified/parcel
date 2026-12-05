//
//  AppearenceSettingsView.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//


import SwiftUI

struct AppearanceSettingsView: View {

    @ObservedObject private var appearance = ParcelAppearance.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            VStack(alignment: .leading, spacing: 10) {
                Text("APPEARANCE")
                    .font(.system(
                        size: 17,
                        weight: .medium,
                        design: .monospaced
                    ))
                    .tracking(3)
                    .foregroundStyle(.white)

                RoundedRectangle(cornerRadius: 2)
                    .fill(appearance.accent)
                    .frame(width: 145, height: 3)
            }

            Text("Make Parcel yours.")
                .font(.system(size: 12))
                .foregroundStyle(ParcelTheme.secondary)

            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Accent color")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white)

                    Text("Choose any color you love.")
                        .font(.system(size: 11))
                        .foregroundStyle(ParcelTheme.secondary)
                }

                Spacer()

                ColorPicker(
                    "Accent color",
                    selection: $appearance.accent,
                    supportsOpacity: false
                )
                .labelsHidden()
            }
            .padding(16)
            .background(ParcelTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                appearance.resetAccent()
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("RESET TO HOT PINK")
                        .tracking(1.5)
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(appearance.accent)
            }
            .buttonStyle(.plain)

        }
        .padding(24)
        .frame(width: 410)
        .background(ParcelTheme.background)
        .preferredColorScheme(.dark)
    }
}

