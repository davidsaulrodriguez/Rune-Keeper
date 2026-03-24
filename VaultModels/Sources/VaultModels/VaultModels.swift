// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import SwiftData

// MARK: - Item Kind

public enum ItemKind: String, Codable, CaseIterable, Sendable {
    case password = "password"
    case secureNote = "secureNote"
    case identity = "identity"
    case paymentCard = "paymentCard"
    case sshKey = "sshKey"
}

// MARK: - Item Status

public enum ItemStatus: String, Codable, CaseIterable, Sendable {
    case active = "active"
    case archived = "archived"
    case deleted = "deleted"
}

// MARK: - Decrypted Payloads (Vaule types only in memory)

public struct PasswordPayload: Codable, Sendable {
    public var username: String = ""
    public var password: String = ""
    public var notes: String? = nil
    public var url: URL? = nil
    
    public init(
        username: String,
        password: String,
        notes: String? = nil,
        url: URL? = nil
    ) {
        self.username = username
        self.password = password
        self.notes = notes
        self.url = url
    }
}

public struct SecureNotePayload: Codable, Sendable {
    public var title: String = ""
    public var content: String = ""
    
    public init(title: String, content: String) {
        self.title = title
        self.title = content
    }
}

public struct IdentityPayload: Codable, Sendable {
    public var firstName: String = ""
    public var middleName: String? = nil
    public var lastName: String = ""
    public var email: String = ""
    public var phone: String? = nil
    public var address: String? = nil
    public var notes: String? = nil
    
    public init(
        firstName: String,
        middleName: String? = nil,
        lastName: String,
        email: String,
        phone: String? = nil,
        address: String? = nil,
        notes: String? = nil
    ) {
        self.firstName = firstName
        self.middleName = middleName
        self.lastName = lastName
        self.email = email
        self.phone = phone
        self.email = email
        self.notes = notes
    }
}

public struct PaymentCardPayload: Codable, Sendable {
    public var cardholderName: String = ""
    public var cardNumber: String = ""      // Encrypted at rest
    public var expiryMonth: Int = 0
    public var expiryYear: Int = 0
    public var cvv: String? = ""            // Encrypted at rest
    public var notes: String? = nil
    
    public init(
        cardholderName: String = "",
        cardNumber: String = "",
        expiryMonth: Int = 0,
        expiryYear: Int = 0,
        cvv: String? = "",
        notes: String? = nil
    ) {
        self.cardholderName = cardholderName
        self.cardNumber = cardNumber
        self.expiryMonth = expiryMonth
        self.expiryYear = expiryYear
        self.cvv = cvv
        self.notes = notes
    }
}

public struct SSHKeyPayload: Codable, Sendable {
    public var keyName: String = ""
    public var publicKey: String = ""
    public var privateKey: String = ""      // Encrypted at rest
    public var passphrase: String?
    public var notes: String?
    
    public init(
        keyName: String = "",
        publicKey: String = "",
        privateKey: String = "",
        passphrase: String? = nil,
        notes: String? = nil
    ) {
        self.keyName = keyName
        self.publicKey = publicKey
        self.privateKey = privateKey
        self.passphrase = passphrase
        self.notes = notes
    }
}

// MARK: - Vault Item

@Model
public final class VaultItem {
    @Attribute(.unique) public var id: UUID
    public var kind: ItemKind
    public var title: String
    public var status: ItemStatus = ItemStatus.active
    public var isFavorite: Bool = false
    public var tags: [String] = []
    
    public var createdAt: Date
    public var updatedAt: Date
    public var deletedAt: Date?
    public var archivedAt: Date?
    
    // Encrypted payload - All sensitive data
    @Attribute(.externalStorage)
    public var encryptedPayload: Data?
    
    // Searchable metadata (NOT sensitive)
    public var searchableTitle: String
    
    public init(
        kind: ItemKind,
        title: String,
        encryptedPayload: Data? = nil,
    ) {
        self.id = UUID()
        self.kind = kind
        self.title = title
        self.searchableTitle = title
        self.encryptedPayload = encryptedPayload
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    public func updateTimestamp() {
        updatedAt = Date()
    }
    
    public func archive() {
        status = .archived
        archivedAt = Date()
        updateTimestamp()
    }
    
    public func restore() {
        status = .active
        archivedAt = nil
        updateTimestamp()
    }
    
    public func trash() {
        status = .deleted
        deletedAt = Date()
        updateTimestamp()
    }
    
    public func untrash() {
        status = .active
        deletedAt = nil
        updateTimestamp()
    }
    
    public func isExpiredTrash(days: Int = 14) -> Bool {
        guard case .deleted = status, let deletedAt else { return false }
        return Date().timeIntervalSince(deletedAt) > TimeInterval(days) * 24 * 60 * 60
    }
}

// MARK: - Vault Metadata

@Model
public final class VaultMetadata {
    @Attribute(.unique) public var id: UUID = UUID()
    
    public var vaultKeyFingerprint: String?
    public var trashRetentionDays: Int = 14
    public var requiresBiometricOnLaunch: Bool = true
    public var autoLockAfterMinutes: Int = 5
    public var lastModified: Date = Date()
    
    public init() {}
}
