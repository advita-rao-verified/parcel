
import SwiftUI

struct ContentView: View {

    private let pink = Color(
        red: 1.0,
        green: 0.0,
        blue: 0.478
    )

    private let card = Color(
        red: 0.065,
        green: 0.065,
        blue: 0.065
    )

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // HEADER
            HStack(alignment: .center) {

                Text("parcel.")
                    .font(.system(
                        size: 39,
                        weight: .regular,
                        design: .serif
                    ))
                    .italic()
                    .tracking(-1.8)
                    .foregroundStyle(.white)

                Spacer()

                Text("YOUR DELIVERIES")
                    .font(.system(size: 9, weight: .medium))
                    .tracking(2)
                    .foregroundStyle(.gray)

                Button {
                    // Settings coming soon
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15))
                        .foregroundStyle(pink)
                        .frame(width: 34, height: 34)
                        .background(
                            Color.white.opacity(0.06),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                }
                .buttonStyle(.plain)
                .padding(.leading, 12)
            }

            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(height: 1)
                .padding(.top, 15)
                .padding(.bottom, 18)

            // PACKAGE DASHBOARD
            HStack(spacing: 18) {

                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(pink.opacity(0.10))
                        .frame(width: 72, height: 72)

                    Image(systemName: "shippingbox")
                        .font(.system(size: 29, weight: .ultraLight))
                        .foregroundStyle(pink)
                }

                VStack(alignment: .leading, spacing: 7) {

                    Text("Nothing on the way.")
                        .font(.system(
                            size: 23,
                            weight: .regular,
                            design: .serif
                        ))
                        .italic()
                        .foregroundStyle(.white)

                    Text("Your next delivery will appear here.")
                        .font(.system(size: 12))
                        .foregroundStyle(.gray)
                }

                Spacer(minLength: 0)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                card,
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(
                        Color.white.opacity(0.09),
                        lineWidth: 1
                    )
            }

            Spacer(minLength: 18)

            // FOOTER
            HStack {
                HStack(spacing: 7) {
                    Circle()
                        .fill(pink)
                        .frame(width: 6, height: 6)

                    Text("00 ACTIVE PACKAGES")
                        .font(.system(size: 10, weight: .medium))
                        .tracking(1.1)
                        .foregroundStyle(.gray)
                }

                Spacer()

                Button {
                    // Add package functionality coming soon
                } label: {
                    HStack(spacing: 9) {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))

                        Text("Add package")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 17)
                    .frame(height: 35)
                    .background(
                        pink,
                        in: RoundedRectangle(cornerRadius: 10)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .frame(width: 500, height: 260)
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
}

