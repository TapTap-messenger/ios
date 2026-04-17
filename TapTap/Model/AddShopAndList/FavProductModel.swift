// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let favouriteProductModel = try? JSONDecoder().decode(FavouriteProductModel.self, from: jsonData)

import Foundation

// MARK: - FavouriteProductModel
struct FavouriteProductModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [FavouriteProductModelBody]?
}

// MARK: - Body
struct FavouriteProductModelBody: Codable {
    var id, userID, productID: Int?
    var createdAt, updatedAt: String?
    var product: Product?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case productID = "productId"
        case createdAt, updatedAt, product
    }
}

// MARK: - Product
struct Product: Codable {
    var id, isApproved, status, isVeg: Int?
    var taxCategoryID, vendorID, categoryID, subCategoryID: Int?
    var quantity: Int?
    var name, description, otherDescription, image: String?
    var barcode, barcodeImage, sku, taxcategory: String?
    var skuImage, brandName, model: String?
    var productType, provisionRate, provision: Int?
    var mrp, minimumSellingPrice, productguarantee, productcategories: String?
    var specificationvalue, categoryspecification, productoptions, addproductoptions: String?
    var shipprofile, title, productcondition: String?
    var isavailablecod: Int?
    var deliverytype, country, tag: String?
    var percentageDiscount: Int?
    var length, width, height: String?
    var dimensionsUnit: Int?
    var weight: String?
    var weightUnit, created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg
        case taxCategoryID = "taxCategoryId"
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case subCategoryID = "subCategoryId"
        case quantity, name, description, otherDescription, image, barcode, barcodeImage, sku, taxcategory, skuImage, brandName, model, productType, provisionRate, provision, mrp, minimumSellingPrice, productguarantee, productcategories, specificationvalue, categoryspecification, productoptions, addproductoptions, shipprofile, title, productcondition, isavailablecod, deliverytype, country, tag, percentageDiscount, length, width, height, dimensionsUnit, weight, weightUnit, created, updated, createdAt, updatedAt
    }
}
