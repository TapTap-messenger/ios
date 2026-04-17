// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:

import Foundation

// MARK: - HomeListModel
struct HomeListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [HomeListModelBody]?
}

struct HomeListData: Codable {
    var posts: [HomeListModelBody]?
    var currentPage, pageSize, totalPages: Int?
}

// MARK: - Body
struct HomeListModelBody: Codable {
    var id, userID, usertype: Int?
    var location, latitude, longitude, caption: String?
    var media: String?
    var mediatype, status, created, updated: Int?
    var viewcount, postViewCount: Int?
    var username: String?
    var userImage: String?
    var mediathumbnail: String?
    var groupId: Int?
    
    enum CodingKeys: String, CodingKey {
        case id,viewcount, postViewCount, groupId
        case userID = "userId"
        case usertype, location, latitude, longitude, caption, media, mediatype, status, created, updated, username, userImage, mediathumbnail
    }

}

struct SalesReportModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [SalesReportBody]?
}

// MARK: - SalesReportBody
struct SalesReportBody: Codable {
    var id, orderCount, cancelCount, returnCount: Int?
    var totalEarning: Int?
    var createdAt: String?
}
