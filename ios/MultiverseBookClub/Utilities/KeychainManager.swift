import Foundation
import Security

/// Secure storage for API keys using iOS Keychain
class KeychainManager {

    static let shared = KeychainManager()

    private init() {}

    // MARK: - Keychain Keys

    private enum KeychainKey: String {
        case openAIAPIKey = "com.multiverse.bookclub.openai.apikey"
        case anthropicAPIKey = "com.multiverse.bookclub.anthropic.apikey"
    }

    // MARK: - Public API

    /// Store OpenAI API key securely
    func setOpenAIAPIKey(_ key: String) throws {
        try save(key, for: .openAIAPIKey)
    }

    /// Retrieve OpenAI API key
    func getOpenAIAPIKey() throws -> String? {
        try retrieve(for: .openAIAPIKey)
    }

    /// Delete OpenAI API key
    func deleteOpenAIAPIKey() throws {
        try delete(for: .openAIAPIKey)
    }

    /// Store Anthropic API key securely
    func setAnthropicAPIKey(_ key: String) throws {
        try save(key, for: .anthropicAPIKey)
    }

    /// Retrieve Anthropic API key
    func getAnthropicAPIKey() throws -> String? {
        try retrieve(for: .anthropicAPIKey)
    }

    /// Delete Anthropic API key
    func deleteAnthropicAPIKey() throws {
        try delete(for: .anthropicAPIKey)
    }

    /// Check if OpenAI API key exists
    func hasOpenAIAPIKey() -> Bool {
        (try? getOpenAIAPIKey()) != nil
    }

    /// Check if Anthropic API key exists
    func hasAnthropicAPIKey() -> Bool {
        (try? getAnthropicAPIKey()) != nil
    }

    // MARK: - Private Keychain Operations

    private func save(_ value: String, for key: KeychainKey) throws {
        guard let data = value.data(using: .utf8) else {
            throw KeychainError.encodingError
        }

        // Delete existing item if present
        try? delete(for: key)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw KeychainError.unhandledError(status: status)
        }
    }

    private func retrieve(for key: KeychainKey) throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            throw KeychainError.unhandledError(status: status)
        }

        guard let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            throw KeychainError.decodingError
        }

        return value
    }

    private func delete(for key: KeychainKey) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unhandledError(status: status)
        }
    }

    // MARK: - Error Handling

    enum KeychainError: LocalizedError {
        case encodingError
        case decodingError
        case unhandledError(status: OSStatus)

        var errorDescription: String? {
            switch self {
            case .encodingError:
                return "Failed to encode value for keychain storage"
            case .decodingError:
                return "Failed to decode value from keychain"
            case .unhandledError(let status):
                if let errorMessage = SecCopyErrorMessageString(status, nil) as String? {
                    return "Keychain error: \(errorMessage)"
                }
                return "Keychain error: \(status)"
            }
        }
    }
}

// MARK: - API Key Validation

extension KeychainManager {

    /// Validate OpenAI API key format
    func validateOpenAIAPIKey(_ key: String) -> Bool {
        // OpenAI keys start with "sk-" and are typically 48-51 characters
        return key.hasPrefix("sk-") && key.count >= 20
    }

    /// Validate Anthropic API key format
    func validateAnthropicAPIKey(_ key: String) -> Bool {
        // Anthropic keys start with "sk-ant-" and are longer
        return key.hasPrefix("sk-ant-") && key.count >= 20
    }
}
