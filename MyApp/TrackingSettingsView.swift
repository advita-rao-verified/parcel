//
//  TrackingSettingsView.swift
//  MyApp
//
//  Created by Advita Rao on 12/5/26.
//


import SwiftUI

struct TrackingSettingsView: View {
    @ObservedObject private var appearance = ParcelAppearance.shared

    @State private var token = ""
    @State private var isConnected = false
    @State private var showToken = false
    @State private var message = ""
    @State private var showingDeleteConfirmation = false
    @State private var isTesting = false
    @State private var connectionResult = ""

    private var accent: Color {
        appearance.accent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            // MARK: - Header

            HStack {
                VStack(alignment: .leading, spacing: 9) {
                    Text("TRACKING API")
                        .font(.system(
                            size: 19,
                            weight: .semibold,
                            design: .monospaced
                        ))
                        .tracking(3)
                        .foregroundStyle(.white)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(accent)
                        .frame(width: 130, height: 3)
                        .shadow(
                            color: accent.opacity(0.5),
                            radius: 7
                        )
                }

                Spacer()

                Image(systemName: "shippingbox.circle")
                    .font(.system(size: 22))
                    .foregroundStyle(accent)
            }

            Text("Connect Ship24 to enable automated package tracking.")
                .font(.system(size: 12))
                .foregroundStyle(.gray)

            // MARK: - Connection Status

            HStack(spacing: 9) {
                Circle()
                    .fill(isConnected ? Color.green : Color.gray)
                    .frame(width: 7, height: 7)

                Text(isConnected ? "TOKEN SAVED" : "NOT CONFIGURED")
                    .font(.system(
                        size: 11,
                        weight: .medium,
                        design: .monospaced
                    ))
                    .tracking(1)
                    .foregroundStyle(isConnected ? .white : .gray)

                Spacer()

                Image(systemName: isConnected ? "checkmark.shield" : "lock.shield")
                    .foregroundStyle(accent)
            }
            .padding(13)
            .background(
                ParcelTheme.card,
                in: RoundedRectangle(cornerRadius: 12)
            )

            // MARK: - Token Input

            VStack(alignment: .leading, spacing: 9) {
                Text("SHIP24 API TOKEN")
                    .font(.system(
                        size: 10,
                        weight: .medium,
                        design: .monospaced
                    ))
                    .tracking(1.2)
                    .foregroundStyle(ParcelTheme.secondary)

                HStack(spacing: 8) {
                    Group {
                        if showToken {
                            TextField("Enter your API token", text: $token)
                        } else {
                            SecureField("Enter your API token", text: $token)
                        }
                    }
                    .textFieldStyle(.plain)
                    .foregroundStyle(.white)
                    .tint(accent)

                    Button {
                        showToken.toggle()
                    } label: {
                        Image(systemName: showToken ? "eye.slash" : "eye")
                            .foregroundStyle(.gray)
                    }
                    .buttonStyle(.plain)
                }
                .padding(13)
                .background(
                    ParcelTheme.card,
                    in: RoundedRectangle(cornerRadius: 12)
                )
            }

            // MARK: - Save Button

            Button {
                saveToken()
            } label: {
                HStack {
                    Image(systemName: "lock.fill")
                    Text("SAVE TOKEN SECURELY")
                }
                .font(.system(
                    size: 11,
                    weight: .semibold,
                    design: .monospaced
                ))
                .tracking(0.6)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(
                    accent,
                    in: RoundedRectangle(cornerRadius: 11)
                )
            }
            .buttonStyle(.plain)
            .disabled(token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            if !message.isEmpty {
                Text(message)
                    .font(.system(size: 11))
                    .foregroundStyle(ParcelTheme.secondary)
            }
            
            // MARK: - Test API Connection

            Button {
                Task {
                    isTesting = true
                    connectionResult = ""

                    defer { isTesting = false }

                    do {
                        let status = try await TrackingService.shared.testConnection()
                        connectionResult = "Connected! Ship24 responded with HTTP \(status)."
                    } catch {
                        connectionResult = "Connection failed: \(error.localizedDescription)"
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    if isTesting {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Image(systemName: "network")
                    }

                    Text(isTesting ? "TESTING..." : "TEST CONNECTION")
                }
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    ParcelTheme.card,
                    in: RoundedRectangle(cornerRadius: 11)
                )
            }
            .buttonStyle(.plain)
            .disabled(!isConnected || isTesting)

            if !connectionResult.isEmpty {
                Text(connectionResult)
                    .font(.system(size: 11))
                    .foregroundStyle(ParcelTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // MARK: - Disconnect

            if isConnected {
                Button("REMOVE SAVED TOKEN") {
                    showingDeleteConfirmation = true
                }
                .font(.system(
                    size: 10,
                    weight: .medium,
                    design: .monospaced
                ))
                .foregroundStyle(.red)
                .buttonStyle(.plain)
            }

            Spacer(minLength: 0)

            Text("Your token is stored locally in macOS Keychain.")
                .font(.system(size: 10))
                .foregroundStyle(.gray)
        }
        .padding(22)
        .frame(width: 410, height: 500)
        .background(ParcelTheme.background)
        .preferredColorScheme(.dark)
        .onAppear {
            isConnected = TrackingService.shared.isConfigured
        }
        .confirmationDialog(
            "Remove Ship24 token?",
            isPresented: $showingDeleteConfirmation
        ) {
            Button("Remove Token", role: .destructive) {
                TrackingService.shared.deleteToken()
                isConnected = TrackingService.shared.isConfigured
                token = ""
                message = "Saved token removed."
            }
        } message: {
            Text("Parcel will no longer have access to your Ship24 token.")
        }
    }

    private func saveToken() {
        let cleaned = token.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleaned.isEmpty else { return }

        if TrackingService.shared.saveToken(cleaned) {
            isConnected = true
            token = ""
            showToken = false
            message = "Token saved securely."
        } else {
            message = "Unable to save token. Please try again."
        }
    }
}

