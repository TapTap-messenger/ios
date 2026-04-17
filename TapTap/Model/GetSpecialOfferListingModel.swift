// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let getSpecialOfferListing = try? JSONDecoder().decode(GetSpecialOfferListing.self, from: jsonData)

import Foundation

// MARK: - GetSpecialOfferListing
struct GetSpecialOfferListing: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GetSpecialOfferListingBody]?
}

// MARK: - Body
struct GetSpecialOfferListingBody: Codable {
    var id, productID, categoryID, vendorID: Int?
    var name, title: String?
    var amount: Int?
    var image: String?
    var specialoffer, startDate, endDate, status: Int?
    var created, updated: Int?
    var createdAt, updatedAt, categoryName, productName: String?

    enum CodingKeys: String, CodingKey {
        case id
        case productID = "productId"
        case categoryID = "categoryId"
        case vendorID = "vendorId"
        case name, title, amount, image, specialoffer, startDate, endDate, status, created, updated, createdAt, updatedAt, categoryName, productName
    }
}
