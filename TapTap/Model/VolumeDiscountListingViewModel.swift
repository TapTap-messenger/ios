import Foundation

// MARK: - VolumeDiscountListingModel
struct VolumeDiscountListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [VolumeDiscountListingModelBody]?
}

// MARK: - Body
struct VolumeDiscountListingModelBody: Codable {
    var id, vendorID: Int?
    var name: String?
    var productID, categoryID, startDate, endDate: Int?
    var discountAmount, minQuantity, created, updated: Int?
    var createdAt, updatedAt, categoryName, productName: String?
    var productPrice: String?

    enum CodingKeys: String, CodingKey {
        case id
        case vendorID = "vendorId"
        case name
        case productID = "productId"
        case categoryID = "categoryId"
        case startDate, endDate, discountAmount, minQuantity, created, updated, createdAt, updatedAt, categoryName, productName, productPrice
    }
}
