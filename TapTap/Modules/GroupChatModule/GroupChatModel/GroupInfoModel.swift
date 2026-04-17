//
//  GroupInfoModel.swift
//  TapTap
//
//  Created by cqlm2 on 16/09/25.
//

import Foundation

// MARK: - CreateGroupModel
struct CreateGroupModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: GroupInfoBody?
}

// MARK: - GroupInfoModel
struct GroupInfoModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: GroupInfoBody?
}

// MARK: - Body
struct GroupInfoBody: Codable {
    var id: Int?
    var name, image: String?
    var userID, isAdmin: Int?
    var description, groupImage: String?
    var groupType, temporaryMessage, sendMessage, sendMedia: Int?
    var addMember, pinMessages, saveContent: Int?
    var createdAt, updatedAt: String?
    var messageInterval: Int?
    var groupmembers: [GroupMember]?
    var roomId, callId, callType: String?
    var isCallActive: Bool?
    var category, subCategory: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, image, groupImage, category, subCategory
        case roomId, callId, isCallActive, callType
        case userID = "userId"
        case description
        case isAdmin = "is_admin"
        case groupType = "group_type"
        case temporaryMessage = "temporary_message"
        case sendMessage = "send_message"
        case sendMedia = "send_media"
        case addMember = "add_member"
        case pinMessages = "pin_messages"
        case saveContent = "save_content"
        case createdAt, updatedAt, groupmembers
        case messageInterval = "message_interval"
    }
}

// MARK: - Groupmember
struct GroupMember: Codable {
    var id, userID, groupID, isAdmin: Int?
    var createdAt, updatedAt, username, userbio: String?
    var userImage: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case groupID = "groupId"
        case isAdmin = "is_admin"
        case createdAt, updatedAt, username, userbio, userImage
    }
}
