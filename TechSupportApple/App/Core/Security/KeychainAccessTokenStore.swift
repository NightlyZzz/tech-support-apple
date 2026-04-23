import Foundation
import Security

final class KeychainAccessTokenStore: AccessTokenStore {
    private let service: String
    private let account = "access-token"
    private let fallbackKey: String

    init(service: String) {
        self.service = service
        self.fallbackKey = service + "." + account
    }

    func saveAccessToken(_ accessToken: String) throws {
        let data = Data(accessToken.utf8)

        do {
            try clearAccessTokenFromKeychain()

            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account,
                kSecValueData as String: data
            ]

            let status = SecItemAdd(query as CFDictionary, nil)

            guard status == errSecSuccess else {
                throw keychainError(status, action: "сохранить")
            }

            clearAccessTokenFromFallback()
        } catch {
            #if DEBUG
            saveAccessTokenToFallback(accessToken)
            #else
            throw error
            #endif
        }
    }

    func loadAccessToken() throws -> String? {
        do {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account,
                kSecReturnData as String: true,
                kSecMatchLimit as String: kSecMatchLimitOne
            ]

            var item: CFTypeRef?
            let status = SecItemCopyMatching(query as CFDictionary, &item)

            if status == errSecItemNotFound {
                #if DEBUG
                return loadAccessTokenFromFallback()
                #else
                return nil
                #endif
            }

            guard status == errSecSuccess else {
                throw keychainError(status, action: "загрузить")
            }

            guard
                let data = item as? Data,
                let accessToken = String(data: data, encoding: .utf8)
            else {
                throw APIError.transportError("Сохраненный токен доступа поврежден")
            }

            return accessToken
        } catch {
            #if DEBUG
            return loadAccessTokenFromFallback()
            #else
            throw error
            #endif
        }
    }

    func clearAccessToken() throws {
        do {
            try clearAccessTokenFromKeychain()
            clearAccessTokenFromFallback()
        } catch {
            #if DEBUG
            clearAccessTokenFromFallback()
            #else
            throw error
            #endif
        }
    }

    private func clearAccessTokenFromKeychain() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw keychainError(status, action: "удалить")
        }
    }

    private func keychainError(_ status: OSStatus, action: String) -> APIError {
        let systemMessage = SecCopyErrorMessageString(status, nil) as String? ?? "Неизвестная ошибка Keychain"
        return APIError.transportError("Не удалось \(action) токен доступа: \(systemMessage)")
    }

    private func saveAccessTokenToFallback(_ accessToken: String) {
        UserDefaults.standard.set(accessToken, forKey: fallbackKey)
    }

    private func loadAccessTokenFromFallback() -> String? {
        UserDefaults.standard.string(forKey: fallbackKey)
    }

    private func clearAccessTokenFromFallback() {
        UserDefaults.standard.removeObject(forKey: fallbackKey)
    }
}
