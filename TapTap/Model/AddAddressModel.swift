// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let addressListModel = try? JSONDecoder().decode(AddressListModel.self, from: jsonData)

import Foundation

// MARK: - AddressListModel
struct AddressListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [AddressListModelBody]?
}

// MARK: - Body
struct AddressListModelBody: Codable {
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
