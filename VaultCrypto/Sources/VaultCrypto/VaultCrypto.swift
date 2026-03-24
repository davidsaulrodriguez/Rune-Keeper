import Foundation
import CryptoKit

public actor CryptoService {
    public enum CryptoError: Error {
        case encryptionFailed
        case decryptionFailed
        case invalidData
        case keyReconstructionFailed
    }
    
    public init() {}
    
    // MARK: - Encryption / Decryption (AES-256-GCM)
    
    public nonisolated func encrypt<T: Encodable>(
        _ value: T,
        using key: SymmetricKey
    ) throws -> Data {
        let encoder = JSONEncoder()
        let plainData = try encoder.encode(value)
        let sealedBox = try AES.GCM.seal(plainData, using: key)
        guard let combined = sealedBox.combined else {
            throw CryptoError.encryptionFailed
        }
        return combined
    }
    
    public nonisolated func decrypt<T: Decodable>(
        _ data: Data,
        as type: T.Type,
        using key: SymmetricKey
    ) throws -> T {
        let sealedBox = try AES.GCM.SealedBox(combined: data)
        let decrypted = try AES.GCM.open(sealedBox, using: key)
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: decrypted)
    }
    
    // MARK: - Symmetric Key Helpers
    
    public nonisolated func generateSymmetricKey() -> SymmetricKey {
        SymmetricKey(size: .bits256)
    }
    
    public nonisolated func keyToData(_ key: SymmetricKey) -> Data {
        key.withUnsafeBytes { Data($0) }
    }
    
    public nonisolated func keyFromData(_ data: Data) throws -> SymmetricKey {
        guard data.count == 32 else {
            throw CryptoError.invalidData
        }
        // Safe in Swift 6 (Xcode 16): data-based init is guaranteed
        return SymmetricKey(data: data)
    }
    
    // MARK: - Password Generation
    
    public struct PasswordOptions: Sendable {
        public var length: Int
        public var includeUppercase: Bool
        public var includeLowercase: Bool
        public var includeNumbers: Bool
        public var includeSymbols: Bool
        
        public init(
            length: Int = 16,
            includeUppercase: Bool = true,
            includeLowercase: Bool = true,
            includeNumbers: Bool = true,
            includeSymbols: Bool = true
        ) {
            self.length = length
            self.includeUppercase = includeUppercase
            self.includeLowercase = includeLowercase
            self.includeNumbers = includeNumbers
            self.includeSymbols = includeSymbols
        }
    }
    
    public nonisolated func generatePassword(
        options: PasswordOptions = PasswordOptions()
    ) -> String {
        var characterPool = ""
        
        if options.includeLowercase {
            characterPool += "abcdefghijklmnopqrstuvwxyz"
        }
        if options.includeUppercase {
            characterPool += "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        }
        if options.includeNumbers {
            characterPool += "0123456789"
        }
        if options.includeSymbols {
            characterPool += "!@#$%^&*()-_=+[]{};:,.<>?/\\|"
        }
        
        guard !characterPool.isEmpty, options.length > 0 else {
            return ""
        }
        
        var password = ""
        password.reserveCapacity(options.length)
        
        for _ in 0..<options.length {
            if let char = characterPool.randomElement() {
                password.append(char)
            }
        }
        
        return password
    }
}
