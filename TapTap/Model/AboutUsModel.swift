// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let aboutUsModel = try? JSONDecoder().decode(AboutUsModel.self, from: jsonData)

import Foundation

// MARK: - AboutUsModel
struct AboutUsModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: AboutUsModelBody?
}

// MARK: - Body
struct AboutUsModelBody: Codable {
    var id: Int?
    var accessor, title, content: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?
}

