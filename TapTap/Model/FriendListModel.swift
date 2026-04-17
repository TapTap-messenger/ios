// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let friendListModel = try? JSONDecoder().decode(FriendListModel.self, from: jsonData)

import Foundation

// MARK: - FriendListModel
struct FriendListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [FriendListModelBody]?
}

// MARK: - Body
struct FriendListModelBody: Codable {
    var id: Int?
    var userId: Int?
    var userImage: String?
    var userName: String?
    var userBio: String?
    var groupStatus: Int?
   // var user: FriendListModelUser?
}

// MARK: - User
struct FriendListModelUser: Codable {
    var id: Int?
    var username, email, phone, image: String?
}

