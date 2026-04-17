//
//  EncrpMailBoxModel.swift
//  TapTap
//
//  Created by cqlm2 on 07/11/25.
//

import Foundation


// MARK: - StoreMailboxModel
struct StoreMailboxModel: Codable {
    var message: String?
    var recipients, ids: [String]?
}

// MARK: - ListMailboxModel
struct ListMailboxModel: Codable {
    var count: Int?
    var items: [MailboxItem]?
    var message: String?
}

// MARK: - Item
struct MailboxItem: Codable {
    var id, topic, ciphertextBlob, createdAt: String?
    var ttlExpiresAt, status: String?

    enum CodingKeys: String, CodingKey {
        case id, topic
        case ciphertextBlob = "ciphertext_blob"
        case createdAt = "created_at"
        case ttlExpiresAt = "ttl_expires_at"
        case status
    }
}

struct DeleteMailboxModel: Codable {
    var message: String?
}
