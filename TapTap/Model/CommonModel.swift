//
//  CommonModel.swift
//  TapTap
//
//  Created by CQL on 17/11/23.
//

import Foundation
import UIKit

struct NewCommonModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: NewCommoBody?
}

// MARK: - Body
struct NewCommoBody: Codable {
    
}

struct ReqCountModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ReqCountModelBody?
}

struct ReqCountModelBody: Codable {
    var friendRequestCount: Int?
    var messageRequestCount: Int?
    
}
struct UniqueCodeModel : Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: UniqueCodeBody?
}
struct UniqueCodeBody : Codable {
    var uniqueId: String?
    var id: Int?
}

// MARK: - OrdercancellistingModel
struct EscrowListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [EscrowListBody]?
}

// MARK: - EscrowListBody
struct EscrowListBody: Codable {
    var id, days, status: Int?
}
struct MyStoryInfoModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [MyStoryInfoBody]?
}

// MARK: - MyStoryInfoBody
struct MyStoryInfoBody: Codable {
    var id, userID: Int?
    var media: String?
    var type, storyConstID: Int?
    var videoDuration: String?
    var storyViewCount, created, updated: Int?
    var createdAt, updatedAt: String?
    var reachPosts: [ReachPost]?
   // var addNewPostImage : UIImage? = UIImage(named: "MicrosoftTeams-image__86 3")
    
    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case media, type
        case storyConstID = "storyConstId"
        case videoDuration, storyViewCount, created, updated, createdAt, updatedAt
        case reachPosts = "reach_posts"
    }
    
}

// MARK: - ReachPost
struct ReachPost: Codable {
    var id, userID, postID, type: Int?
    var reaction: String?
    var created, updated: Int?
    var createdAt, updatedAt, userName, userImage: String?
    var coins: String?
    
    enum CodingKeys: String, CodingKey {
        case id,coins
        case userID = "userId"
        case postID = "postId"
        case type, reaction, created, updated, createdAt, updatedAt, userName, userImage
    }
}


struct CheckUserNameModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: CheckUserNameBody?
}

// MARK: - Body
struct CheckUserNameBody: Codable {
    var available: Bool?
}


struct RtmTokenModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: RtmTokenBody?
}

// MARK: - Body
struct RtmTokenBody: Codable {
    var rtmToken: String?
}
