//
//  GroupCallModel.swift
//  TapTap
//
//  Created by cqlm2 on 08/01/26.
//

import Foundation
// MARK: - GroupCallModel
struct GroupCallingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: GroupCallingBody?
}

// MARK: - GroupCallingBody
struct GroupCallingBody: Codable {
    var callID, roomID, liveKitURL, liveKitToken: String?
    var participants: [String]?

    enum CodingKeys: String, CodingKey {
        case callID = "callId"
        case roomID = "roomId"
        case liveKitURL = "liveKitUrl"
        case liveKitToken, participants
    }
}
