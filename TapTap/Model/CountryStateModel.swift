// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let countryStateModel = try? JSONDecoder().decode(CountryStateModel.self, from: jsonData)

import Foundation

// MARK: - CountryStateModel
struct CountryStateModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [CountryStateModelBody]?
}

// MARK: - Body
struct CountryStateModelBody: Codable {
    var id: Int?
    var name: String?
    var countryID: Int?
    var countryCode: String?
    var countryName: String?
    var stateCode: String?
    var type: String?
    var latitude, longitude: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case countryID = "country_id"
        case countryCode = "country_code"
        case countryName = "country_name"
        case stateCode = "state_code"
        case type, latitude, longitude
    }
}

enum CountryCode: String, Codable {
    case countryCodeIN = "IN"
}

enum CountryName: String, Codable {
    case india = "India"
}

enum TypeEnum: String, Codable {
    case state = "state"
    case unionTerritory = "Union territory"
}
