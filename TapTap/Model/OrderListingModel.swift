// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let orderListingModel = try? JSONDecoder().decode(OrderListingModel.self, from: jsonData)

import Foundation

// MARK: - OrderListingModel
struct OrderListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: OrderListingData?
}
struct OrderListingData: Codable {
    var orders: [OrderListingModelBody]?
    var listing: [OrderListingModelBody]?
    var currentPage,pageSize,totalPages: Int?
}
// MARK: - Body
struct OrderListingModelBody: Codable {
    var id: Int?
    var orderNo: String?
    var orderStatus, customerID: Int?
    var addressid, deliveryoptions, netAmount, taxCharged: String?
    var adminCommission, total: String?
    var paymentMethod: Int?
    var deliveryDate, deliverySlot: String?
    var created, updated: Int?
    var createdAt, updatedAt, avgRating, comments, reason: String?
    var orderItems: [OrderItem]?
    var customer: Customer?
    var deliveryTime, days: Int?
    var status : Int?
    enum CodingKeys: String, CodingKey {
        case id, orderNo, orderStatus, comments, reason, status
        case customerID = "customerId"
        case addressid, deliveryoptions, netAmount, taxCharged, adminCommission, total, paymentMethod, deliveryDate, deliverySlot, created, updated, createdAt, updatedAt, avgRating, orderItems, customer, deliveryTime, days
    }
}

// MARK: - Customer
struct Customer: Codable {
    var id: Int?
    var email, name: String?
}

// MARK: - OrderItem
struct OrderItem: Codable {
    var id, orderID, vendorID, productID: Int?
    var isReturn, isCancel, isReceived, orderStatus: Int?
    var status: Int?
    var netAmount: String?
    var qty, escrowTime, deliveryTime, days: Int?
    var taxCharged, shippingCharges, adminCommission, total: String?
    var created, updated: Int?
    var createdAt, updatedAt, productName: String?
    var productType: Int?
    var cancellationPeriod, brandName, vendorName: String?
    var productImage: String?
    var isRated: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case orderID = "orderId"
        case vendorID = "vendorId"
        case productID = "productId"
        case isReturn, isCancel, isReceived, orderStatus, status, netAmount, qty, escrowTime, deliveryTime, days, taxCharged, shippingCharges, adminCommission, total, created, updated, createdAt, updatedAt, productName, productType, cancellationPeriod, brandName, vendorName, productImage, isRated
    }
}



// MARK: - OrderreturnlistingModel
struct OrderreturnlistingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [OrderreturnlistingBody]?
}

// MARK: -  OrderreturnlistingBody
struct  OrderreturnlistingBody: Codable {
    var id, status, productID: Int?
    var orderno: String?
    var orderID, customerID, vendorID: Int?
    var reason, comments: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, status
        case productID = "productId"
        case orderno
        case orderID = "orderId"
        case customerID = "customerId"
        case vendorID = "vendorId"
        case reason, comments, created, updated, createdAt, updatedAt
    }
}


// MARK: - OrderListModel
struct OrderListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: OrderListBody?
}

// MARK: - OrderListBody
struct OrderListBody: Codable {
    var id: Int?
    var orderNo: String?
    var orderStatus, customerID: Int?
    var addressid, deliveryoptions, netAmount, taxCharged: String?
    var adminCommission, total: String?
    var paymentMethod: Int?
    var deliveryDate, deliverySlot: String?
    var created, updated: Int?
    var createdAt, updatedAt, avgRating: String?
    var orderItems: [OrderItem]?
    var customer: Customer?

    enum CodingKeys: String, CodingKey {
        case id, orderNo, orderStatus
        case customerID = "customerId"
        case addressid, deliveryoptions, netAmount, taxCharged, adminCommission, total, paymentMethod, deliveryDate, deliverySlot, created, updated, createdAt, updatedAt, avgRating, orderItems, customer
    }
}

