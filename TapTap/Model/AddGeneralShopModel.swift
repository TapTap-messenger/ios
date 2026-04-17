// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let addGeneralShopDetailsModel = try? JSONDecoder().decode(AddGeneralShopDetailsModel.self, from: jsonData)

import Foundation

// MARK: - AddGeneralShopDetailsModel
struct AddGeneralShopDetailsModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: AddGeneralShopDetailsModelBody?
}

// MARK: - Body
struct AddGeneralShopDetailsModelBody: Codable {
    var id, userID: Int?
    var name, phone, country, region: String?
    var postCode, returnPeriod, cancellationPeriod: String?
    var deliveryType: Int?
    var language, street, town, contact: String?
    var description, firstName, lastName, phoneNumber: String?
    var isReturn: Int?
    var shopNumber, shopAddress, state, city: String?
    var zipCode, country2, bannerImage, logo: String?
    var createdAt, updatedAt: String?
    var avgRating, isRating, isFav: Int?
    var userImage, email, shopLink: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case name, phone, country, region, postCode, returnPeriod, cancellationPeriod, deliveryType, language, street, town, contact, description
        case firstName = "first_name"
        case lastName = "last_name"
        case phoneNumber = "phone_number"
        case isReturn
        case shopNumber = "shop_number"
        case shopAddress = "shop_address"
        case state, city, zipCode, country2, bannerImage, logo, createdAt, updatedAt, avgRating, isRating, isFav, userImage, email, shopLink
    }
}
