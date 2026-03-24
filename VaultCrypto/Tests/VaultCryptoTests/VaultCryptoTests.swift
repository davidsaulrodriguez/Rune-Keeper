import Testing
@testable import VaultCrypto

@Test func roundTripEncryption() async throws {
    let service = CryptoService()
    let key = service.generateSymmetricKey()
    
    struct TestStruct: Codable {
        let message: String
    }
    
    let original = TestStruct(message: "Hello, world!")
    let encrypted = try service.encrypt(original, using: key)
    let decrypted = try service.decrypt(encrypted, as: TestStruct.self, using: key)
    
    #expect(decrypted.message == "Hello, world!")
}
