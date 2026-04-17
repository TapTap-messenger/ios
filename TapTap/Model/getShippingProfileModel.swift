// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let getShippingProfileModel = try? JSONDecoder().decode(GetShippingProfileModel.self, from: jsonData)

import Foundation

// MARK: - GetShippingProfileModel
struct GetShippingProfileModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GetShippingProfileModelBody]?
}

// MARK: - Body
struct GetShippingProfileModelBody: Codable {
    var id, vendorID: Int?
    var fname, lname, phone, address: String?
    var latitude, longitude: Int?
    var state, city, rate, rateName: String?
    var zone, cost, conditions, itemWeight: String?
    var minWeight, maxWeight, itemPrice, minPrice: String?
    var maxPrice: String?
    var zipcode: Int?
    var country, countryCode: String?
    var isAllRegionSelected: Int?
    var createdAt, updatedAt: String?
    var shippingCountries: [ShippingCountry]?
    var deliveryOption: [DeliveryOption]?
    var states: [State]?

    enum CodingKeys: String, CodingKey {
        case id
        case vendorID = "vendorId"
        case fname, lname, phone, address, latitude, longitude, state, city, rate
        case rateName = "rate_name"
        case zone, cost, conditions
        case itemWeight = "item_weight"
        case minWeight = "min_weight"
        case maxWeight = "max_weight"
        case itemPrice = "item_price"
        case minPrice = "min_price"
        case maxPrice = "max_price"
        case zipcode, country, countryCode, isAllRegionSelected, createdAt, updatedAt, shippingCountries, deliveryOption, states
    }
}

// MARK: - DeliveryOption
struct DeliveryOption: Codable {
    var id: Int?
    var option: String?
}

// MARK: - ShippingCountry
struct ShippingCountry: Codable {
    var id: Int?
    var country, countryCode: String?
}

// MARK: - State
struct State: Codable {
    var id, state, stateCode: String?
}
