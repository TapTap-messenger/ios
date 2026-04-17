// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let topUserListing = try? JSONDecoder().decode(TopUserListing.self, from: jsonData)

import Foundation

// MARK: - TopUserListing
struct TopUserListing: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [TopUserListingBody]?
}

// MARK: - Body
struct TopUserListingBody: Codable {
    var id, role, verified, status: Int?
    var username, email: String?
    var vaporianaCount: Int?
    var userDetail: UserDetail?

    enum CodingKeys: String, CodingKey {
        case id, role, verified, status, username, email
        case vaporianaCount = "vaporiana_count"
        case userDetail
    }
}

// MARK: - UserDetail
struct UserDetail: Codable {
    var name: String?
    var image: String?
}

