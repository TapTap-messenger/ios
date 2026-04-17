// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let countriesModel = try? JSONDecoder().decode(CountriesModel.self, from: jsonData)

import Foundation

// MARK: - CountriesModel
struct CountriesModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [CountriesModelBody]?
}

// MARK: - Body
struct CountriesModelBody: Codable {
    var id: Int?
    var country, code: String?
}

// MARK: - GetStateModel
struct GetStateModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GetStateModelBody]?
}

// MARK: - GetStateModelBody
struct GetStateModelBody: Codable {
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
