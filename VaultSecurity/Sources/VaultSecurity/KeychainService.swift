//
//  KeychainService.swift
//  VaultSecurity
//
//  Created by David Rodriguez on 3/24/26.
//


import Foundation
import Security

public actor KeychainService {
    public enum KeychainError: Error {
        case itemNotFound
        case duplicateItem
        case saveFailed(OSStatus)
        case deleteFailed(OSStatus)
        case unexpectedStatus(OSStatus)
    }
    
    // Use your app’s bundle identifier as the Keychain service name.
    // This keeps all Rune Keeper secrets logically grouped.
    private let service: String
    
    public init(service: String = "com.enyutech.apple.Rune-Keeper") {
        self.service = service
    }
    
    // MARK: - Store / Retrieve Symmetric Key
    
    /// Stores raw key bytes in the Keychain using kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
    /// which is recommended for sensitive data that should only be available while the device
    /// is unlocked and must not migrate to other devices.[web:88][web:96]
    public func storeVaultKey(
        _ keyData: Data,
        account: String = "vaultKey"
    ) throws {
        // Delete any existing item first to avoid errSecDuplicateItem.
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(deleteQuery as CFDictionary)
        
        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly // highly sensitive, non-migrating[web:88][web:96]
        ]
        
        let status = SecItemAdd(addQuery as CFDictionary, nil)
        switch status {
        case errSecSuccess:
            return
        case errSecDuplicateItem:
            throw KeychainError.duplicateItem
        default:
            throw KeychainError.saveFailed(status)
        }
    }
    
    /// Retrieves the stored vault key data from the Keychain.
    public func retrieveVaultKey(
        account: String = "vaultKey"
    ) throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        switch status {
        case errSecSuccess:
            guard let data = result as? Data else {
                throw KeychainError.unexpectedStatus(status)
            }
            return data
        case errSecItemNotFound:
            throw KeychainError.itemNotFound
        default:
            throw KeychainError.unexpectedStatus(status)
        }
    }
    
    /// Deletes the vault key from the Keychain.
    public func deleteVaultKey(
        account: String = "vaultKey"
    ) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        switch status {
        case errSecSuccess, errSecItemNotFound:
            return
        default:
            throw KeychainError.deleteFailed(status)
        }
    }
}
