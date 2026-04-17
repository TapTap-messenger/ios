// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let sendMessageModel = try? JSONDecoder().decode(SendMessageModel.self, from: jsonData)

import Foundation

// MARK: - SendMessageModel
struct SendMessageModel: Codable {
    var userID, user2ID, messageType: Int?
    var message: String?
    var isForword: Int?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case user2ID = "user2Id"
        case messageType, message, isForword
    }
}
