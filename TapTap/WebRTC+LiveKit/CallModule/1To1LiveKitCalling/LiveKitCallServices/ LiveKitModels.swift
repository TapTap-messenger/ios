//
//   LiveKitModels.swift
//  TapTap
//
//  Created by cqlm2 on 02/03/26.
//

import Foundation

struct OneToOneCallModel: Codable {
    let success: Bool?
    let code: Int?
    let message: String?
    let body: CallBody?
}

struct CallBody: Codable {
    let callId: String?
    let roomId: String?
    let liveKitUrl: String?
    let liveKitToken: String?
    let toUserId: String?
    let toUserName: String?
    let toUserImage: String?
}

struct ParticipantUpdate: Codable {
    
    var allJoinedUsers: [String]?
    var newParticipants: [String]?
    var callId: String?
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.callId = try container.decodeIfPresent(String.self, forKey: .callId)
        
        if let stringAllJoined = try? container.decodeIfPresent([String].self, forKey: .allJoinedUsers) {
            allJoinedUsers = stringAllJoined
        } else if let intAllJoined = try? container.decodeIfPresent([Int].self, forKey: .allJoinedUsers) {
            allJoinedUsers = intAllJoined.map { String($0) }
        }
        
        if let stringNewParticipants = try? container.decodeIfPresent([String].self, forKey: .newParticipants) {
            newParticipants = stringNewParticipants
        } else if let intNewParticipants = try? container.decodeIfPresent([Int].self, forKey: .newParticipants) {
            newParticipants = intNewParticipants.map { String($0) }
        }
            
    }
    
}
