// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let getSellerAccountModel = try? JSONDecoder().decode(GetSellerAccountModel.self, from: jsonData)

import Foundation

// MARK: - GetSellerAccountModel
struct GetSellerAccountModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GetSellerAccountModelBody]?
}

// MARK: - Body
struct GetSellerAccountModelBody: Codable {
    var id: Int?
    var username, email: String?
    var status: Int?
}
