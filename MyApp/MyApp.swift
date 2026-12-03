import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            Image("parcel-logo")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 16)
                .accessibilityLabel("Parcel")
        }
        .menuBarExtraStyle(.window)
    }
}
