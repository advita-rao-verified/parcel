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
