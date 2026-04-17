// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let categoryRequestListModel = try? JSONDecoder().decode(CategoryRequestListModel.self, from: jsonData)

import Foundation

// MARK: - CategoryRequestListModel
struct CategoryRequestListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [CategoryRequestListModelBody]?
}

// MARK: - Body
struct CategoryRequestListModelBody: Codable {
    var id, categoryID: Int?
    var name: String?
    var status: Int?
    var category: Category?

    enum CodingKeys: String, CodingKey {
        case id
        case categoryID = "categoryId"
        case name, status, category
    }
}

// MARK: - Category
struct Category: Codable {
    var id: Int?
    var name: String?
}

