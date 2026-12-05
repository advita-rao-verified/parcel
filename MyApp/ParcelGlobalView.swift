//
//  ParcelGlobalView.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//


import SwiftUI
import MapKit

struct ParcelGlobeView: View {
    @ObservedObject private var appearance = ParcelAppearance.shared

    @State private var camera = MapCameraPosition.camera(
        MapCamera(
            centerCoordinate: CLLocationCoordinate2D(
                latitude: 15,
                longitude: -25
            ),
            distance: 35_000_000,
            heading: 0,
            pitch: 0
        )
    )

    private var accent: Color {
        appearance.accent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack {
                Text("PACKAGE WORLDVIEW")
                    .font(.system(
                        size: 12,
                        weight: .semibold,
                        design: .monospaced
                    ))
                    .tracking(1.5)
                    .foregroundStyle(.white)

                Spacer()

                Image(systemName: "globe")
                    .foregroundStyle(accent)
            }

            ZStack {
                Circle()
                    .stroke(
                        accent.opacity(0.22),
                        lineWidth: 2
                    )
                    .blur(radius: 9)

                Circle()
                    .stroke(
                        accent.opacity(0.9),
                        lineWidth: 1
                    )

                Map(position: $camera, interactionModes: [.pan, .rotate]) {
                }
                .mapStyle(.imagery(elevation: .flat))
                .mapControlVisibility(.hidden)
                .clipShape(Circle())
                .padding(3)
            }
            .frame(width: 230, height: 230)
            .frame(maxWidth: .infinity)

            HStack {
                Text("DRAG TO EXPLORE")
                    .foregroundStyle(.gray)

                Spacer()

                Circle()
                    .fill(accent)
                    .frame(width: 5, height: 5)

                Text("INTERACTIVE")
                    .foregroundStyle(accent)
            }
            .font(.system(
                size: 10,
                weight: .medium,
                design: .monospaced
            ))
        }
        .padding(20)
        .background(
            ParcelTheme.card,
            in: RoundedRectangle(cornerRadius: 17)
        )
        .preferredColorScheme(.dark)
    }
}
