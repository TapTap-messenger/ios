//
//  GroupRequestsModel.swift
//  TapTap
//
//  Created by cqlm2 on 17/09/25.
//

import Foundation
// MARK: - GroupRequestsModel
struct GroupRequestsModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GroupRequestsBody]?
}

// MARK: - GroupRequestsBody
struct GroupRequestsBody: Codable {
    var id, userID, groupID, isAdmin: Int?
    var isJoin: Int?
    var createdAt, updatedAt, username, userbio: String?
    var userImage: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case groupID = "groupId"
        case isAdmin = "is_admin"
        case isJoin = "is_join"
        case createdAt, updatedAt, username, userbio, userImage
    }
}
