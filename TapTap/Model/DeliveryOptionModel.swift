// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let deliveryOptionModel = try? JSONDecoder().decode(DeliveryOptionModel.self, from: jsonData)

import Foundation

// MARK: - DeliveryOptionModel
struct DeliveryOptionModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [DeliveryOptionModelBody]?
}

// MARK: - Body
struct DeliveryOptionModelBody: Codable {
    var id: Int?
    var option: String?
}
