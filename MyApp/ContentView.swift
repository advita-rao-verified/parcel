
import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Header
            HStack(spacing: 12) {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 19))
                    .foregroundStyle(.white)

                Text("Parcel")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)

                Spacer()

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }
            .frame(height: 32)

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(height: 1)
                .padding(.top, 14)

            // MARK: - Empty State
            HStack(spacing: 16) {
                Image(systemName: "shippingbox")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(.gray)

                VStack(alignment: .leading, spacing: 5) {
                    Text("No packages yet")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)

                    Text("Your deliveries will appear here.")
                        .font(.system(size: 12))
                        .foregroundStyle(.gray)
                }

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // MARK: - Add Package
            Button {
                // We'll add functionality later
            } label: {
                Label("Add Package", systemImage: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
            }
            .buttonStyle(.borderedProminent)
            .tint(.white)
        }
        .padding(22)
        .frame(width: 500, height: 260)
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
}

