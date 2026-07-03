// Managers/AuthManager.swift — Session state + Keychain token storage

import Foundation
import Security
import Combine

@MainActor
final class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published private(set) var isLoggedIn: Bool = false
    @Published private(set) var currentUser: APIUser?

    private let accessKey  = "meowmove.accessToken"
    private let refreshKey = "meowmove.refreshToken"

    var accessToken: String? { KeychainHelper.load(key: accessKey) }
    private var storedRefreshToken: String? { KeychainHelper.load(key: refreshKey) }

    private init() {
        isLoggedIn = accessToken != nil
    }

    // MARK: - Auth actions

    func login(phone: String, otpCode: String, displayName: String?) async throws -> APIUser {
        let req = LoginRequest(
            provider: "phone",
            providerUid: phone,
            otpCode: otpCode,
            displayName: displayName
        )
        let resp: LoginResponse = try await APIClient.shared.post("/auth/login", body: req, requiresAuth: false)
        persist(tokens: resp.tokens, user: resp.user)
        return resp.user
    }

    func refreshTokens() async throws {
        guard let token = storedRefreshToken else { throw APIClientError.unauthorized }
        let req = RefreshRequest(refreshToken: token)
        let resp: RefreshResponse = try await APIClient.shared.post("/auth/refresh", body: req, requiresAuth: false)
        KeychainHelper.save(key: accessKey,  value: resp.tokens.accessToken)
        KeychainHelper.save(key: refreshKey, value: resp.tokens.refreshToken)
    }

    func logout() {
        KeychainHelper.delete(key: accessKey)
        KeychainHelper.delete(key: refreshKey)
        isLoggedIn  = false
        currentUser = nil
    }

    // MARK: - Private

    private func persist(tokens: TokenPair, user: APIUser) {
        KeychainHelper.save(key: accessKey,  value: tokens.accessToken)
        KeychainHelper.save(key: refreshKey, value: tokens.refreshToken)
        currentUser = user
        isLoggedIn  = true
    }
}

// MARK: - Keychain helper

enum KeychainHelper {
    static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecValueData:   data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass:            kSecClassGenericPassword,
            kSecAttrAccount:      key,
            kSecReturnData:       true,
            kSecMatchLimit:       kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(key: String) {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
