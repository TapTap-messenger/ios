// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let regionCountryModel = try? JSONDecoder().decode(RegionCountryModel.self, from: jsonData)

import Foundation

// MARK: - RegionCountryModel
struct RegionCountryModel: Codable {
    var status: String?
    var statusCode: Int?
    var version, access: String?
    var RegionCountryModeldata: [String: Datum]?

    enum CodingKeys: String, CodingKey {
        case status
        case statusCode = "status-code"
        case version, access, RegionCountryModeldata
    }
}

// MARK: - Datum
struct Datum: Codable {
    var country: String?
    var region: Region?
}

enum Region: String, Codable {
    case asia = "Asia"
}
