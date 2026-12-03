import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            HStack {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)

                Text("Parcel")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)

                Spacer()

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }

            Divider()
                .overlay(Color.white.opacity(0.1))

            VStack(spacing: 12) {
                Image(systemName: "shippingbox")
                    .font(.system(size: 38, weight: .ultraLight))
                    .foregroundStyle(.gray)

                Text("No packages yet")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                Text("Your deliveries will appear here.")
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 35)

            Button {
                // Add package functionality comes later
            } label: {
                Label("Add Package", systemImage: "plus")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.borderedProminent)
            .tint(.white)
        }
        .padding(22)
        .frame(width: 350)
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
}
