// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let topSellerListing = try? JSONDecoder().decode(TopSellerListing.self, from: jsonData)

import Foundation

// MARK: - TopSellerListing
struct TopSellerListing: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [TopSellerListingBody]?
}

// MARK: - Body
struct TopSellerListingBody: Codable {
    var id, role, verified, status: Int?
    var username, email, phone: String?
    var vaporianaCount, shopID: Int?
    var image: String?

    enum CodingKeys: String, CodingKey {
        case id, role, verified, status, username, email, phone
        case vaporianaCount = "vaporiana_count"
        case shopID = "shopId"
        case image
    }
}

