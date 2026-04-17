// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let productPerformanceModel = try? JSONDecoder().decode(ProductPerformanceModel.self, from: jsonData)

import Foundation

// MARK: - ProductPerformanceModel
struct ProductPerformanceModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ProductPerformanceModelBody?
}

// MARK: - Body
struct ProductPerformanceModelBody: Codable {
    var topPerformance, mostRefund, frequentlyAdded: [FrequentlyAdded]?
}

// MARK: - FrequentlyAdded
struct FrequentlyAdded: Codable {
    var id, wishlistUserCount: Int?
    var productName, sku: String?
    var image: String?
    var productCount: Int?
    var name: String?

    enum CodingKeys: String, CodingKey {
        case id
        case wishlistUserCount = "wishlist_user_count"
        case productName, sku, image
        case productCount = "product_count"
        case name
    }
}

