//
//  WebRtcShareExtManager.swift
//  TapTap
//
//  Created by cqlm2 on 16/12/25.
//

import UIKit
import Foundation
import CryptoKit
import Clibsodium
import Sodium

final class WebRtcShareExtManager: NSObject {
    
    static let shared = WebRtcShareExtManager()
    
    private let sodium = Sodium()
    private var encryptionKey: SymmetricKey?
    private var sodiumKey: Bytes?
    
    private override init() {
        super.init()
    }
    
    func deriveKey(from roomId: String) {
        let digest = SHA256.hash(data: Data(roomId.utf8))
        sodiumKey = Array(digest)
        print("Sodium key is-----",Array(digest))
    }
    
    func initWebRtc(roomID: String) {
        self.deriveKey(from: roomID)
    }
 
    
    func encryptMessage(_ data: Data) throws -> Data {
       guard let key = sodiumKey else {
           throw NSError(domain: "EncryptionError", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "Encryption key not set"])
       }
       
       
       // Encrypt with nonce
       guard let (cipher, nonce) = sodium.aead.xchacha20poly1305ietf.encrypt(message: [UInt8](data),
                                                                             secretKey: key,
                                                                             additionalData: nil) else {
           throw NSError(domain: "EncryptionError", code: 2,
                         userInfo: [NSLocalizedDescriptionKey: "Encryption failed"])
       }
       
       // Prepend nonce to ciphertext
       return Data(nonce + cipher)
   }
    
    func deriveRecipientPkBase64(userId: String, roomId: String) -> String {
       let input = "\(userId)@\(roomId)"
       guard let inputData = input.data(using: .utf8) else { return "" }
       
       // Compute SHA-256 hash
       let hash = SHA256.hash(data: inputData)
       
       // Convert to Data
       let hashData = Data(hash)
       
       // Return Base64 (no line breaks)
       return hashData.base64EncodedString()
   }
    
    
}
