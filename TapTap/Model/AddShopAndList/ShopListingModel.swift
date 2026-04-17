// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let shopListingModel = try? JSONDecoder().decode(ShopListingModel.self, from: jsonData)

import Foundation

// MARK: - ShopListingModel
struct ShopListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ShopListingModelBody?
}

// MARK: - Body
struct ShopListingModelBody: Codable {
    var generalshop: Generalshop?
    var address: Address?
    var language: Language?
    var media: Media?
}

// MARK: - Address
struct Address: Codable {
    var firstName, lastName, phoneNumber, shopAddress: String?
    var shopNumber, state, zipCode, city: String?
    var country: String?

    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case phoneNumber = "phone_number"
        case shopAddress = "shop_address"
        case shopNumber = "shop_number"
        case state, zipCode, city, country
    }
}

// MARK: - Generalshop
struct Generalshop: Codable {
    var name, lastName, country, phone: String?
    var region, postCode, returnPeriod, cancellationPeriod: String?
    var deliveryType: Int?

    enum CodingKeys: String, CodingKey {
        case name
        case lastName = "last_name"
        case country, phone, region, postCode, returnPeriod, cancellationPeriod, deliveryType
    }
}

// MARK: - Language
struct Language: Codable {
    var town, contact, street, language: String?
    var description, postCode: String?
}

// MARK: - Media
struct Media: Codable {
    var bannerImage, logo: String?
}
