// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let taxCategoryModel = try? JSONDecoder().decode(TaxCategoryModel.self, from: jsonData)

import Foundation

// MARK: - TaxCategoryModel
struct TaxCategoryModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [TaxCategoryModelBody]?
}

// MARK: - Body
struct TaxCategoryModelBody: Codable {
    var id: Int?
    var taxCategory: String?
    var status: Int?
}

// MARK: - TaxListModel
struct TaxListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [TaxListModelBody]?
}

// MARK: - Body
struct TaxListModelBody: Codable {
    var id, status, vendorID, taxCategoryID: Int?
      var taxInPercent, taxValue: Int?
      var taxCategoryName, productName, productCategoryName: String?

      enum CodingKeys: String, CodingKey {
          case id, status
          case vendorID = "vendorId"
          case taxCategoryID = "taxCategoryId"
          case taxInPercent, taxValue, taxCategoryName, productName, productCategoryName
      }
}
