// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let similarProductModel = try? JSONDecoder().decode(SimilarProductModel.self, from: jsonData)

import Foundation

// MARK: - SimilarProductModel
struct SimilarProductModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [SimilarProductModelBody]?
}

// MARK: - Body
struct SimilarProductModelBody: Codable {
    var id, vendorID: Int?
    var name, recommandationName: String?
    var image: String?
    var price: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case vendorID = "vendorId"
        case name, recommandationName, image, price, createdAt, updatedAt
    }
}
