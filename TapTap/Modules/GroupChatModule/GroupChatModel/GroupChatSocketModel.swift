//
//  GroupChatSocketModel.swift
//  TapTap
//
//  Created by cqlm2 on 24/10/25.
//

import Foundation

struct GroupMembersResponse: Codable {
    let groupId: String?
    let members: [GroupChatMember]?
}

struct GroupChatMember: Codable {
    let userId: String?
    let deviceId: String?
}

struct GroupMembersJoinedResponse: Codable {
    let groupId: String?
    let userId: String?
    let deviceId: String?
}

struct GroupMembersLeftResponse: Codable {
    let groupId: String?
    let userId: String?
    let deviceId: String?
}

struct ReceiveGroupOfferResponse: Codable {
    let groupId: String?
    let toUserId: String?
    let toDeviceId: String?
    let fromUserId: String?
    let fromDeviceId: String?
    let sdp: String?
}

struct ReceiveGroupAnswerResponse: Codable {
    let groupId: String?
    let toUserId: String?
    let toDeviceId: String?
    let fromUserId: String?
    let fromDeviceId: String?
    let sdp: String?
    
}

struct ReceiveGroupCandidateResponse: Codable {
    let toUserId: String?
    let groupId: String?
    let toDeviceId: String?
    let fromUserId: String?
    let fromDeviceId: String?
    let sdpMid: String?
    let sdpMLineIndex: Int?
    let sdp: String?
    
    
}
