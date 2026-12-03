import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            Image(systemName: "shippingbox")
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 16)
        }
        .menuBarExtraStyle(.window)
    }
}

