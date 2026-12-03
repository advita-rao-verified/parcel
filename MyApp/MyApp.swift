import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            Image(systemName: "shippingbox")
                .resizable()
                .scaledToFill()
                .frame(width: 32, height: 15)
                .clipped()
        }
        .menuBarExtraStyle(.window)
    }
}

