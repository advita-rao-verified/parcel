//
//  BudgetEditor.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//
import SwiftUI

// MARK: - In-Popup Budget Editor

struct BudgetEditor: View {
    @ObservedObject private var appearance = ParcelAppearance.shared
    @Binding var budget: Double

    let onSave: () -> Void
    let onCancel: () -> Void

    @State private var draftBudget = 150.0

    private var pink: Color {
        appearance.accent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            // Header
            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    Text("MONTHLY BUDGET")
                        .font(
                            .system(
                                size: 17,
                                weight: .medium,
                                design: .monospaced
                            )
                        )
                        .tracking(3)
                        .foregroundStyle(.white)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(pink)
                        .frame(width: 125, height: 2)
                        .shadow(
                            color: pink.opacity(0.5),
                            radius: 6
                        )
                }

                Spacer()

                Button {
                    onCancel()
                } label: {
                    Image(systemName: "xmark")
                        .font(
                            .system(
                                size: 13,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }

            // Description
            Text(
                "Set your monthly online shopping limit."
            )
            .font(.system(size: 13))
            .foregroundStyle(Color(white: 0.65))

            // Input
            VStack(alignment: .leading, spacing: 10) {
                Text("YOUR LIMIT")
                    .font(
                        .system(
                            size: 10,
                            weight: .medium
                        )
                    )
                    .tracking(1.5)
                    .foregroundStyle(.gray)

                HStack(spacing: 8) {
                    Text("$")
                        .foregroundStyle(
                            pink.opacity(0.75)
                        )

                    TextField(
                        "150",
                        value: $draftBudget,
                        format: .number
                    )
                    .textFieldStyle(.plain)
                    .foregroundStyle(.white)
                }
                .font(
                    .system(
                        size: 17,
                        weight: .regular
                    )
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    Color(white: 0.09),
                    in: RoundedRectangle(cornerRadius: 12)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            Color.white.opacity(0.12),
                            lineWidth: 1
                        )
                }
            }

            // Actions
            HStack {
                Button("Cancel") {
                    onCancel()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.gray)

                Spacer()

                Button {
                    budget = max(0, draftBudget)
                    onSave()
                } label: {
                    HStack(spacing: 9) {
                        Text("SAVE BUDGET")

                        Image(
                            systemName: "arrow.up.right"
                        )
                    }
                    .font(
                        .system(
                            size: 11,
                            weight: .semibold
                        )
                    )
                    .tracking(1)
                    .foregroundStyle(pink)
                }
                .buttonStyle(.plain)
                .disabled(
                    !draftBudget.isFinite
                    || draftBudget < 0
                )
            }
        }
        .padding(28)
        .frame(width: 410)
        .background(
            Color.black,
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    Color.white.opacity(0.08),
                    lineWidth: 1
                )
        }
        .preferredColorScheme(.dark)
        .onAppear {
            draftBudget = budget
        }
    }
}

