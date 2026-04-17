//
//  WebRTCChatModel.swift
//  TapTap
//
//  Created by cqlm2 on 10/10/25.
//

import Foundation

struct PendingMessageEntityModel {
    let id: String
    let roomId: String
    let senderId: String
    let receiverId: String
    let message: String
    let messageType: Int16
    let timestamp: Int64
    let file: Data?
    let retryCount: Int16 = 0
    let replyToId: String
}

struct ChatMessageModel: Codable {
    let id: String
    let roomId: String
    let senderId: String
    let receiverId: String
    let messageType: Int
    let message: String
    let timestamp: Int64
    let extensionStr: String?
    let isForward: Int
    let deliveryStatus: Int
    let isFromCurrentUser: Bool
    let replyToId: String
}

struct GroupChatMessageModel {
    var id: String
    var groupId: String
    var senderId: String
    var senderName: String
    var senderImage: String
    var receiverId: String
    var messageType: Int
    var message: String
    var timestamp: Int64
    var deliveryStatus: Int
    var isFromCurrentUser: Bool
    var replyToId: String
}

enum ChatMessageType: Int {
    case plainText = 1
    case image = 2
    case video = 3
    case audio = 4
    case pdf = 5
    case postImage = 6
    case postVideo = 7
    case storyImage = 8
    case storyVideo = 9
    case callLogs = 10
}

enum ChatMediaMsgType: Int16 {
    case image = 1
    case video = 2
    case audio = 3
    case pdf = 4
    case postImage = 5
    case postVideo = 6
    case storyImage = 7
    case storyVideo = 8
}
