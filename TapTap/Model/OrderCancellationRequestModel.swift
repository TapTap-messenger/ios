// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let orderCancellationRequestModel = try? JSONDecoder().decode(OrderCancellationRequestModel.self, from: jsonData)

import Foundation

// MARK: - OrderCancellationRequestModel
struct OrderCancellationRequestModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [OrderCancellationRequestModelBody]?
}

// MARK: - Body
struct OrderCancellationRequestModelBody: Codable {
    var id, status: Int?
    var orderno: String?
    var orderID, productID, customerID, vendorID: Int?
    var reason, comments: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?
    var vendor, customer: OrderCancellationRequestModelCustomer?

    enum CodingKeys: String, CodingKey {
        case id, status, orderno
        case orderID = "orderId"
        case productID = "productId"
        case customerID = "customerId"
        case vendorID = "vendorId"
        case reason, comments, created, updated, createdAt, updatedAt, vendor, customer
    }
}

// MARK: - Customer
struct OrderCancellationRequestModelCustomer: Codable {
    var id: Int?
    var username, email, phone: String?
    var role: Int?
}
