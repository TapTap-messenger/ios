// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let getOtherProfileViewModel = try? JSONDecoder().decode(GetOtherProfileViewModel.self, from: jsonData)

import Foundation

// MARK: - GetOtherProfileViewModel
struct GetOtherProfileViewModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: GetOtherProfileViewModelBody?
}

// MARK: - Body
struct GetOtherProfileViewModelBody: Codable {
    var ranking, alreadyFrind, frindCount: Int?
    var userDetail: UserDetails?
    var stories: [Story]?
    var posts: Posts?
}

// MARK: - Posts
struct Posts: Codable {
    var count: Int?
    var rows: [Row]?
}

// MARK: - Row
struct Row: Codable {
    var id, userID, usertype: Int?
    var location, latitude, longitude, caption: String?
    var media, mediathumbnail: String?
    var mediatype, viewcountstatus, commentstatus, accessibility: Int?
    var status, created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case usertype, location, latitude, longitude, caption, media, mediathumbnail, mediatype, viewcountstatus, commentstatus, accessibility, status, created, updated, createdAt, updatedAt
    }
}

// MARK: - Story
struct Story: Codable {
    var id: Int?
    var media: String?
    var type: Int?
}

// MARK: - UserDetail
struct UserDetails: Codable {
    var id, userID, role, verified: Int?
    var status: Int?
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
    var isNotification,  lightCameraAction: Int?
    var payoutAmount, wallet: Double?
    var groupStatus: Int?
    
    enum CodingKeys: String, CodingKey {
        case id, groupStatus
        case userID = "userId"
        case role, verified, status, wallet, shopLink, takenToday, username, email, countryCode, referralCode, phone, countryCodePhone, forgotPasswordHash, notificationStatus, myPoints, joinBy, myRefrelCode, signuptype
        case facebookID = "facebookId"
        case googleID = "googleId"
        case selectedCategory, isCategoryUpdated, isCategory, otp, country, state, isUpdated, created, updated, createdAt, updatedAt, name, bio, image, categoryids, isNotification, payoutAmount, lightCameraAction
    }
}
