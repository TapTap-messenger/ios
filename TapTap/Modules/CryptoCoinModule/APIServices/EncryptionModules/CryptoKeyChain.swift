import Foundation
import WalletCore
import CryptoKit
import Security
import CommonCrypto
import web3swift
import BigInt
import CryptoSwift
import SolanaSwift
// MARK: - Mnemonic Generation & Key Derivation


func generateMnemonic() -> String? {
    // 128 bit entropy = 12 words
    guard let wallet = HDWallet(strength: 128, passphrase: "") else {
        return ""
    }
    return wallet.mnemonic
}

func deriveAddresses(mnemonic: String) -> (eth: String, xrp: String, sol: String)? {
    let wallet = HDWallet(mnemonic: mnemonic, passphrase: "")
    
    guard
        let ethAddress = wallet?.getAddressForCoin(coin: .ethereum).description,
        let xrpAddress = wallet?.getAddressForCoin(coin: .xrp).description,
        let solAddress = wallet?.getAddressForCoin(coin: .solana).description
    else {
        print("Error deriving addresses")
        return nil
    }
    
    return (ethAddress, xrpAddress, solAddress)
}

func restoreWalletFromUserInput(mnemonicInput: String) throws -> (eth: String, xrp: String, sol: String) {
    // 1. Validate mnemonic
    guard Mnemonic.isValid(mnemonic: mnemonicInput) else {
        throw CryptoError.restoreError
    }
    
    // 2. Encrypt and store securely
    try encryptAndStoreMnemonic(mnemonicInput)
    
    // 3. Re-derive wallet addresses
    guard let addresses = deriveAddresses(mnemonic: mnemonicInput) else {
        throw CryptoError.walletCreationFailed
    }
    
    return addresses
}



// MARK: - Secure Storage with AES-GCM & Keychain

func encryptAndStoreMnemonic(_ mnemonic: String) throws {
    // Load or regenerate AES-GCM key from keychain
    let symmetricKey: SymmetricKey
    if let storedKeyData = try? loadKeyFromKeychain() {
        symmetricKey = SymmetricKey(data: storedKeyData)
    } else {
        symmetricKey = SymmetricKey(size: .bits256)
        try storeKeyInKeychain(key: symmetricKey)
    }
    
    let data = Data(mnemonic.utf8)
    let sealedBox = try AES.GCM.seal(data, using: symmetricKey)
    guard let combined = sealedBox.combined else {
        throw NSError(domain: "Encryption", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get combined ciphertext"])
    }
    
    // Store encrypted mnemonic Base64 encoded in Keychain
    try saveToKeychain(key: "encrypted_mnemonic", data: combined.base64EncodedString())
}

func loadEncryptedMnemonic() throws -> String {
    let encryptedBase64 = try loadFromKeychain(key: "encrypted_mnemonic")
    print("Keychain Data Found: \(encryptedBase64)")
    guard let encryptedData = Data(base64Encoded: encryptedBase64) else {
        throw NSError(domain: "Decryption", code: -2, userInfo: [NSLocalizedDescriptionKey: "Invalid Base64 data"])
    }
    
    let symmetricKeyData = try loadKeyFromKeychain()
    let symmetricKey = SymmetricKey(data: symmetricKeyData)
    
    let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
    let decryptedData = try AES.GCM.open(sealedBox, using: symmetricKey)
    guard let mnemonic = String(data: decryptedData, encoding: .utf8) else {
        throw NSError(domain: "Decryption", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode mnemonic"])
    }
    
    return mnemonic
}

// MARK: - Keychain Helpers

func saveToKeychain(key: String, data: String) throws {
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccount as String: key,
        kSecValueData as String: Data(data.utf8),
        kSecAttrSynchronizable as String: false,
        kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    ]
    SecItemDelete(query as CFDictionary)
    let status = SecItemAdd(query as CFDictionary, nil)
    if status != errSecSuccess {
        throw NSError(domain: "Keychain", code: Int(status), userInfo: nil)
    }
}

func loadFromKeychain(key: String) throws -> String {
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccount as String: key,
        kSecReturnData as String: true,
        kSecAttrSynchronizable as String: false,
        kSecMatchLimit as String: kSecMatchLimitOne
    ]
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status != errSecSuccess {
        throw NSError(domain: "Keychain", code: Int(status), userInfo: nil)
    }
    guard let data = item as? Data, let str = String(data: data, encoding: .utf8) else {
        throw NSError(domain: "Keychain", code: -1, userInfo: nil)
    }
    return str
}

func storeKeyInKeychain(key: SymmetricKey) throws {
    let keyData = key.withUnsafeBytes { Data($0) }
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccount as String: "encryption_key",
        kSecValueData as String: keyData,
        kSecAttrSynchronizable as String: false,
        kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    ]
    SecItemDelete(query as CFDictionary)
    let status = SecItemAdd(query as CFDictionary, nil)
    if status != errSecSuccess {
        throw NSError(domain: "Keychain", code: Int(status), userInfo: nil)
    }
}

func loadKeyFromKeychain() throws -> Data {
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccount as String: "encryption_key",
        kSecReturnData as String: true,
        kSecAttrSynchronizable as String: false,
        kSecMatchLimit as String: kSecMatchLimitOne
    ]
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status != errSecSuccess {
        throw NSError(domain: "Keychain", code: Int(status), userInfo: nil)
    }
    guard let data = item as? Data else {
        throw NSError(domain: "Keychain", code: -1, userInfo: nil)
    }
    return data
}




// MARK: - Error Handling

enum CryptoError: Error {
    case encodingFailed
    case transactionCreationFailed
    case invalidAddress
    case walletCreationFailed
    case privateKeyGenerationFailed
    case unsupportedCoin
    case invalidURL
    case networkError(statusCode: Int, underlyingError: Error? = nil)
    case parsingError
    case emptyResponse
    case serverError(message: String)
    case unknownError
    case conversionError
    case transactionError
    case restoreError
    
    var localizedDescription: String {
        switch self {
        case .walletCreationFailed:
            return "Failed to create wallet from mnemonic"
        case .privateKeyGenerationFailed:
            return "Failed to generate private key"
        case .unsupportedCoin:
            return "Unsupported cryptocurrency"
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let statusCode, let underlyingError):
            if let underlyingError = underlyingError {
                return "Network error (status: \(statusCode)): \(underlyingError.localizedDescription)"
            }
            return "Network error (status: \(statusCode))"
        case .parsingError:
            return "Failed to parse response"
        case .emptyResponse:
            return "Empty response from server"
        case .serverError(let message):
            return message
        case .unknownError:
            return "Unknown error occurred"
        case .conversionError:
            return "Value conversion failed"
        case .transactionError:
            return "Transaction creation failed"
        case .invalidAddress:
            return "Invalid ETH Address"
        case .transactionCreationFailed:
            return "Failed to Creation transaction"
            
        case .encodingFailed:
            return "Encoding Failed"
        case .restoreError:
            return "Failed to restore Mnemonic"
        }
    }
}


