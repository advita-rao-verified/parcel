import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            Image(systemName: "shippingbox")
        }
        .menuBarExtraStyle(.window)
    }
}
