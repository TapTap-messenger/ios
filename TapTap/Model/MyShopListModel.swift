
import Foundation

// MARK: - MyShopListingModel
struct MyShopListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: MyShopListingModelBody?
}

// MARK: - Body
struct MyShopListingModelBody: Codable {
    var generalshop: Generalshops?
    var address: Addresss?
    var language: Languages?
    var media: Medias?
}

// MARK: - Address
struct Addresss: Codable {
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
struct Generalshops: Codable {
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
struct Languages: Codable {
    var town, contact, street, language: String?
    var description, postCode: String?
}

// MARK: - Media
struct Medias: Codable {
    var bannerImage, logo: String?
}
