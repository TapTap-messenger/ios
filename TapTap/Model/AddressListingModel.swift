// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let addressListinModel = try? JSONDecoder().decode(AddressListinModel.self, from: jsonData)

import Foundation

// MARK: - AddressListinModel
struct AddressListinModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [AddressListinModelBody]?
}

// MARK: - Body
struct AddressListinModelBody: Codable {
    var id, isDefault: Int?
    var firstname, lastname: String?
    var userID: Int?
    var address, country, phone, shopno: String?
    var city, state, postalcode, latitude: String?
    var longitude: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, isDefault, firstname, lastname
        case userID = "userId"
        case address, country, phone, shopno, city, state, postalcode, latitude, longitude, created, updated, createdAt, updatedAt
    }
}
