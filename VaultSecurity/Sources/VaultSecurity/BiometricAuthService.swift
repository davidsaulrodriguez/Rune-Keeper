//
//  BiometricAuthService.swift
//  VaultSecurity
//
//  Created by David Rodriguez on 3/24/26.
//


import Foundation
import LocalAuthentication

@MainActor
public final class BiometricAuthService: ObservableObject {
    public enum AuthError: Error {
        case biometricsNotAvailable
        case userCancelled
        case evaluationFailed(Error)
    }
    
    @Published public private(set) var isAuthenticated = false
    @Published public private(set) var isEvaluating = false
    
    private let context: LAContext
    
    public init(context: LAContext = LAContext()) {
        self.context = context
    }
    
    // MARK: - Capability
    
    /// Returns true if the device supports biometrics (Face ID / Touch ID).[web:85][web:91]
    public func canAuthenticateWithBiometrics() -> Bool {
        var error: NSError?
        let policy = LAPolicy.deviceOwnerAuthenticationWithBiometrics
        return context.canEvaluatePolicy(policy, error: &error)
    }
    
    /// Returns the biometry type (none / Touch ID / Face ID).
    public func biometricType() -> LABiometryType {
        context.biometryType
    }
    
    // MARK: - Authentication
    
    /// Prompts the user with biometrics (and optionally passcode) to unlock the app.
    ///
    /// Uses LocalAuthentication’s evaluatePolicy API, which presents the system
    /// Face ID / Touch ID UI and returns success/failure.[web:85][web:91][web:97]
    public func authenticate(
        allowPasscodeFallback: Bool = true,
        reason: String = "Unlock your vault"
    ) async throws {
        isEvaluating = true
        defer { isEvaluating = false }
        
        let policy: LAPolicy = allowPasscodeFallback
            ? .deviceOwnerAuthentication        // biometrics or passcode[web:83]
            : .deviceOwnerAuthenticationWithBiometrics
        
        var authError: NSError?
        guard context.canEvaluatePolicy(policy, error: &authError) else {
            throw AuthError.biometricsNotAvailable
        }
        
        do {
            let success = try await context.evaluatePolicy(policy, localizedReason: reason)
            if success {
                isAuthenticated = true
            }
        } catch let error as LAError {
            switch error.code {
            case .userCancel, .systemCancel, .appCancel:
                throw AuthError.userCancelled
            default:
                throw AuthError.evaluationFailed(error)
            }
        } catch {
            throw AuthError.evaluationFailed(error)
        }
    }
    
    public func reset() {
        isAuthenticated = false
        context.invalidate()
    }
}
