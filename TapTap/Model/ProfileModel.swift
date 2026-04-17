// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let profileModel = try? JSONDecoder().decode(ProfileModel.self, from: jsonData)

import Foundation

// MARK: - ProfileModel
struct ProfileModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ProfileModelBody?
}

// MARK: - Body
struct ProfileModelBody: Codable {
    var id, userID, role, verified: Int?
    var status : Int?
    var wallet : Double?
    var shopLink: String?
    var takenToday: Int?
    var username, email, countryCode, referralCode: String?
    var phone, countryCodePhone, forgotPasswordHash: String?
    var notificationStatus, myPoints: Int?
    var joinBy, myRefrelCode: String?
    var signuptype: Int?
    var facebookID, googleID, selectedCategory: String?
    var isCategoryUpdated, isCategory, otp: Int?
    var country, state: String?
    var isUpdated, created, updated: Int?
    var createdAt, updatedAt, name, bio: String?
    var image, categoryids: String?
    var isNotification : Int?
    var payoutAmount: Double?
    var uniqueId: String?
    
    
    enum CodingKeys: String, CodingKey {
        case id, uniqueId
        case userID = "userId"
        case role, verified, status, wallet, shopLink, takenToday, username, email, countryCode, referralCode, phone, countryCodePhone, forgotPasswordHash, notificationStatus, myPoints, joinBy, myRefrelCode, signuptype
        case facebookID = "facebookId"
        case googleID = "googleId"
        case selectedCategory, isCategoryUpdated, isCategory, otp, country, state, isUpdated, created, updated, createdAt, updatedAt, name, bio, image, categoryids, isNotification, payoutAmount
    }
}
// MARK: - FriendReqModel
struct FriendReqModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [FriendReqBody]?
}

// MARK: - Body
struct FriendReqBody: Codable {
    var id, status: Int?
    var userID, senderName: String?
    var senderImage: String?
    
    enum CodingKeys: String, CodingKey {
        case id, status
        case userID = "userId"
        case senderName = "SenderName"
        case senderImage
    }
}

// MARK: - BlockUserModel
struct BlockedListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [BlockedListBody]?
}

// MARK: - Body
struct  BlockedListBody: Codable {
    var id, userID, user2ID: Int?
    var createdAt, updatedAt, blockByName, blockToName: String?
    var userImage: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case user2ID = "user2Id"
        case createdAt, updatedAt, blockByName, blockToName, userImage
    }
}
