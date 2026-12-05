//
//  ParcelTheme.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//



import SwiftUI
import AppKit
import Combine

enum ParcelTheme {

    static let defaultAccent = Color(
        red: 1.0,
        green: 0.0,
        blue: 0.478
    )

    static let background = Color.black

    static let card = Color(
        red: 0.075,
        green: 0.075,
        blue: 0.075
    )

    static let secondary = Color(white: 0.62)

    static let accentStorageKey = "parcel.accentColor"
}

@MainActor
final class ParcelAppearance: ObservableObject {

    static let shared = ParcelAppearance()

    @Published var accent: Color {
        didSet {
            saveAccent()
        }
    }

    private init() {
        if let saved = UserDefaults.standard.data(
            forKey: ParcelTheme.accentStorageKey
        ),
        let nsColor = try? NSKeyedUnarchiver.unarchivedObject(
            ofClass: NSColor.self,
            from: saved
        ) {
            accent = Color(nsColor: nsColor)
        } else {
            accent = ParcelTheme.defaultAccent
        }
    }

    private func saveAccent() {
        let nsColor = NSColor(accent)

        if let data = try? NSKeyedArchiver.archivedData(
            withRootObject: nsColor,
            requiringSecureCoding: true
        ) {
            UserDefaults.standard.set(
                data,
                forKey: ParcelTheme.accentStorageKey
            )
        }
    }

    func resetAccent() {
        accent = ParcelTheme.defaultAccent
    }
}
