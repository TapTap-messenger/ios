

// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let cartListingModel = try? JSONDecoder().decode(CartListingModel.self, from: jsonData)

import Foundation

// MARK: - CartListingModel
struct CartListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: CartListingModelBody?
}

// MARK: - Body
struct CartListingModelBody: Codable {
    var cart:  [CartListingModelCart]?
    var subTotal: Double?
    var itemCount, shippingCharges: Int?
    var totalTaxCharges: Double?

    enum CodingKeys: String, CodingKey {
        case cart, subTotal
        case itemCount = "ItemCount"
        case shippingCharges, totalTaxCharges
    }
}

// MARK: - Cart
struct CartListingModelCart: Codable {
    var id, userID, qty, productID: Int?
    var price: String?
    var product: CartListingModelProduct?
    var shippingCharges: Int?
    var taxCharges, totalAmount: Double?

    enum CodingKeys: String, CodingKey {
        case id, userID, qty, productID, price, product, shippingCharges, taxCharges
        case totalAmount = "TotalAmount"
    }
}

// MARK: - Product
struct CartListingModelProduct: Codable {
    var id: Int?
    var name, mrp: String?
    var vendorID, categoryID: Int?
    var volumeDiscount, specialOffer: String?
    var image: String?
    var netamount: Double?

    enum CodingKeys: String, CodingKey {
        case id, name, mrp
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case volumeDiscount = "VolumeDiscount"
        case specialOffer, image, netamount
    }
}
