//
//  ContentView.swift
//  Rune Keeper
//
//  Created by David Rodriguez on 3/22/26.
//

import SwiftUI
import VaultModels
import VaultCrypto
import VaultSecurity

struct ContentView: View {
    let crypto = CryptoService()
    let keychain = KeychainService()
    @StateObject var auth = BiometricAuthService()
    @State private var username: String = ""
    @State private var password: String = ""
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Rune Keeper")
                .font(.largeTitle)
            
            Divider()
            
            Button("Test biometrics") {
                Task {
                    do {
                        try await auth.authenticate()
                        print("Auth OK: ", auth.isAuthenticated)
                    } catch {
                        print("Auth Failed: ", error)
                    }
                }
            }
            
            Button("Test keychain + crypto") {
                Task {
                    do {
                        let key = crypto.generateSymmetricKey()
                        let keyData = crypto.keyToData(key)
                        try await keychain.storeVaultKey(keyData)
                        
                        let loadedData = try await keychain.retrieveVaultKey()
                        let loadedKey = try crypto.keyFromData(loadedData)
                        
                        let payload = PasswordPayload(
                            username: username,
                            password: password
                        )
                        let encrypted = try crypto.encrypt(payload, using: loadedKey)
                        let decrypted = try crypto.decrypt(encrypted, as: PasswordPayload.self, using: loadedKey)
                        print("Decrypted username:", decrypted.username)
                    } catch {
                        print("Error:", error)
                    }
                }
            }
            
            Divider()
            
            Form {
                TextField("Username", text: $username)
                    .textContentType(.username)
                    .autocorrectionDisabled(true)
                
                TextField("Password", text: $password)
                    .textContentType(.password)
                    .autocorrectionDisabled(true)

                
                
                Button("Test Crypto") {
                    Task {
                        let key = crypto.generateSymmetricKey()
                        let payload = PasswordPayload(
                            username: username,
                            password: password
                        )
                        
                        do {
                            let encrypted = try crypto.encrypt(payload, using: key)
                            
                            print("Encrypted: \(encrypted)")
                            
                            let decrypted = try crypto.decrypt(
                                encrypted,
                                as: PasswordPayload.self,
                                using: key
                            )
                            
                            print("Decrypted username: \(decrypted.username)")
                        } catch {
                            print("Crypto error: \(error)")
                        }
                    }
                }
            }
            
            Divider()
            Text("VaultModels is linked!\nTest Below check console for output.")
                .font(.subheadline)
            Button("Create dummy item") {
                let item = VaultItem(kind: .password, title: "Test")
                print("""
                Created item: \(item.title)
                Created id: \(item.id)
                """)
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
