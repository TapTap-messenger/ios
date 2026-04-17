// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let userCategorylistingModel = try? JSONDecoder().decode(UserCategorylistingModel.self, from: jsonData)

import Foundation

// MARK: - UserCategorylistingModel
struct UserCategorylistingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [SelectedCategory]?
}

// MARK: - Body
struct UserCategorylistingModelBody: Codable {
    var id: Int?
    var name: String?
    var image: String?
}


// MARK: - AmountAccColorModel
struct ShopProdcutsModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [ProductDetaiBody]?
}

// MARK: - AmountAccColorModel
struct ShopRatingReviewModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ShopRatingBody?
}

struct ShopRatingBody: Codable {
    var rat1, rat2, rat3, rat4, rat5,recommendation : Double?
    var  totalCount, shopRated: Int?
    var avgRating: Double?
}
