// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let totalUserListModel = try? JSONDecoder().decode(TotalUserListModel.self, from: jsonData)

import Foundation

// MARK: - TotalUserListModel
struct TotalUserListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [TotalUserListModelBody]?
}

// MARK: - Body
struct TotalUserListModelBody: Codable {
    var id, friendshipStatus: Int?
    var username, email, phone: String?
    var image: String?
}
