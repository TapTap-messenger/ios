//
//  GroupListModel.swift
//  TapTap
//
//  Created by cqlm2 on 16/09/25.
//

import Foundation

// MARK: - GroupChatListModel
struct GroupChatListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GroupChatListBody]?
}

// MARK: - Body
struct GroupChatListBody: Codable {
    var id, userID, groupID, isAdmin: Int?
    var createdAt, updatedAt, groupName: String?
    var groupImage, categoryName, subCategoryName: String?
    var description: String?
    var memberCount, groupType, isJoin: Int?
    var lastMessageTime: Int64?
    
    enum CodingKeys: String, CodingKey {
        case id, memberCount
        case userID = "userId"
        case groupID = "groupId"
        case isAdmin = "is_admin"
        case groupType = "group_type"
        case isJoin = "is_join"
        case createdAt, updatedAt, groupName, groupImage
        case categoryName, subCategoryName, description
        
    }
}
