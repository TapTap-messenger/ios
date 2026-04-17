// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let messageListModel = try? JSONDecoder().decode(MessageListModel.self, from: jsonData)

import Foundation
import UIKit
// MARK: - MessageListModelElement
struct MessageListModelElement: Codable {
    
    var id, userid, user2ID, lastMsgID: Int?
       var typing, senderType, receiverType, deletedID: Int?
       var createdAt, updatedAt: String?
       var userID, msgID: Int?
       var username, userimage: String?
       var unreadcount, translationStatus: Int?
       var lastMessage: String?
       var onlinestatus, friendshipStatus: Int?
       var role: String?
       var created, msgType, isMuted, isPinned: Int?
       var groupName, groupImage: String?
  
    
       enum CodingKeys: String, CodingKey {
           case id, userid, translationStatus, friendshipStatus
           case user2ID = "user2id"
           case lastMsgID = "last_msg_id"
           case typing, senderType
           case receiverType = "ReceiverType"
           case deletedID = "deleted_id"
           case createdAt = "created_at"
           case updatedAt = "updated_at"
           case userID = "user_id"
           case msgID = "msgId"
           case username, userimage, unreadcount, lastMessage, onlinestatus, role, created
           case msgType = "msg_type"
           case isMuted, isPinned, groupName, groupImage
          
       }
}

typealias MessageListModel = [MessageListModelElement]

// MARK: - ShareEarnModel
struct ChatHistoryModel: Codable {
    var messages: [GetMessageModelElement]?
    var pagination: Pagination?
    var isBlockByMe, isBlockByOther: Int?
}

struct Pagination: Codable {
    var page, limit, totalMessages, totalPages: Int?
}

// MARK: - GetMessageModelElement
struct GetMessageModelElement: Codable {
    var id, productID, userid, constantid: Int?
    var message: String?
    var msgType, readStatus: Int?
    var thumbnail: String?
    var quoteMsgID: Int?
    var senderName: String?
    var receiverImage,SenderImage, media: String?
    var quoteMessage: String?
    var user2ID, deletedID, createdAt: Int?
    var mediaType, mediaThumbnail, updatedAt: String?
    var escrowModelExtension: String?
    var postId: Int?
    var isPlaying: Bool? = false
    var isLoading: Bool? = false
    var isResuming: Bool? = false
    var currentTime: TimeInterval? = 0
    var duration: TimeInterval? = 0
    var audioUrl: String? = ""
    var storyMedia, storyType : String?
    var reactions: [MsgReaction]?
    var isExpanded : Bool? = false
    
       enum CodingKeys: String, CodingKey {
           case id, SenderImage, media, mediaType, postId, mediaThumbnail, storyMedia, storyType
           case productID = "productId"
           case userid, constantid, message, msgType
           case readStatus = "read_status"
           case thumbnail
           case quoteMsgID = "quoteMsgId"
           case senderName = "SenderName"
           case receiverImage = "ReceiverImage"
           case quoteMessage
           case user2ID = "user2id"
           case deletedID = "deletedId"
           case createdAt, updatedAt
           case escrowModelExtension = "extension"
           case isPlaying, isLoading, isResuming
           case reactions, currentTime, duration, audioUrl
       }
}

typealias GetMessageModel = [GetMessageModelElement]

// MARK: - Reaction
struct MsgReaction: Codable {
    var id, senderID, receiverID, messageID: Int?
    var reaction: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case senderID = "senderId"
        case receiverID = "receiverId"
        case messageID = "messageId"
        case reaction, created, updated, createdAt, updatedAt
    }
}



struct DeleteMsgModel : Codable {
    var msgId: Int?
    var success_message : String?
}
struct BlockUserModel : Codable {
    var blockByOther, blockStatus, blockByMe: Int?
    var success_message : String?
}

// MARK: - ViewPostModel
struct ViewPostModel: Codable {
    var success: Bool?
    var message: String?
    var body: ViewPostBody?
}

// MARK: - Body
struct ViewPostBody: Codable {
    var postID: Int?
    var postCount: HomeListModelBody?

    enum CodingKeys: String, CodingKey {
        case postID = "postId"
        case postCount
    }
}

// MARK: - TypingStatusModel
struct TypingStatusModel: Codable {
    var message: String?
    var type: Int?
    var isShow: Bool?
    var userID: Int?

    enum CodingKeys: String, CodingKey {
        case message, type, isShow
        case userID = "userId"
    }
}


struct ReactionResponse: Codable {
    let body: ReactionBody?
    let successMessage: String?

    enum CodingKeys: String, CodingKey {
        case body
        case successMessage = "success_message"
    }
}

struct ReactionBody: Codable {
    let messageId: Int?
    let reaction: String?
    let receiverId: Int?
    let senderId: Int?
}
