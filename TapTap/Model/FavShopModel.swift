import Foundation

// MARK: - FavShopModel
struct FavShopModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [FavShopModelBody]?
}

// MARK: - Body
struct FavShopModelBody: Codable {
    var id, userID, shopID: Int?
    var createdAt, updatedAt: String?
    var shop: Shop?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case shopID = "shopId"
        case createdAt, updatedAt, shop
    }
}

// MARK: - Shop
struct Shop: Codable {
    var id, userID: Int?
    var name, phone, country, region: String?
    var postCode, returnPeriod, cancellationPeriod: String?
    var deliveryType: Int?
    var language, street, town, contact: String?
    var description, firstName, lastName, phoneNumber: String?
    var isReturn: Int?
    var shopNumber, shopAddress, state, city: String?
    var zipCode, country2: String?
    var bannerImage, logo: String?
    var createdAt, updatedAt: String?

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
        case state, city, zipCode, country2, bannerImage, logo, createdAt, updatedAt
    }
}
