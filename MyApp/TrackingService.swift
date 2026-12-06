//
//  TrackingService.swift
//  MyApp
//
//  Created by Advita Rao on 12/5/26.
//


import Foundation
import Security

// MARK: - Ship24 Tracking Service

final class TrackingService {

    static let shared = TrackingService()

    private let keychainService = "com.parcel.ship24"
    private let keychainAccount = "apiToken"

    private init() {}

    // MARK: - Save API Token

    func saveToken(_ token: String) -> Bool {
        let data = Data(token.utf8)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]

        // Remove an existing token before saving.
        SecItemDelete(query as CFDictionary)

        var attributes = query
        attributes[kSecValueData as String] = data

        let result = SecItemAdd(
            attributes as CFDictionary,
            nil
        )

        return result == errSecSuccess
    }

    // MARK: - Read API Token

    func loadToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?

        let status = SecItemCopyMatching(
            query as CFDictionary,
            &result
        )

        guard status == errSecSuccess,
              let data = result as? Data
        else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    // MARK: - Delete API Token

    func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]

        SecItemDelete(query as CFDictionary)
    }

    // MARK: - Check Configuration

    var isConfigured: Bool {
        guard let token = loadToken() else {
            return false
        }

        return !token.isEmpty
    }
}


import Foundation

// MARK: - Ship24 API Networking

extension TrackingService {

    enum APIError: LocalizedError {
        case missingToken
        case invalidResponse
        case httpError(Int)

        var errorDescription: String? {
            switch self {
            case .missingToken:
                return "No Ship24 API token is saved."

            case .invalidResponse:
                return "Ship24 returned an invalid response."

            case .httpError(let status):
                return "Ship24 returned HTTP status \(status)."
            }
        }
    }

    func testConnection() async throws -> Int {
        guard let token = loadToken(), !token.isEmpty else {
            throw APIError.missingToken
        }

        let url = URL(
            string: "https://api.ship24.com/public/v1/trackers"
        )!

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let (_, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }

        return httpResponse.statusCode
    }
}

