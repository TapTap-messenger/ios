//
//  WebRtcCallSession.swift
//  TapTap
//
//  Created by cqlm2 on 12/12/25.
//

import Foundation


struct CallParticipant: Codable {
    let userId: String
}

struct CallSession: Codable {
    let callId: String
    let type: WebRtcCallType
    let participants: [CallParticipant]
    
    var state: WebRtcCallState = .idle
    var createdAt: Int64 = Int64(Date().timeIntervalSince1970)
    
    var startedAt: Int64?
    var endedAt: Int64?
    
    var isMuted: Bool = false
    var isSpeakerOn: Bool = false
    var isLocalVideoEnabled: Bool = false
    var isRemoteVideoEnabled: Bool = false
}


struct LiveKitIncomingCallModel: Codable {
    let liveKitToken: String?
    let liveKitUrl: String?
    let roomId: String?
    let userImage: String?
    let userId: String?
    let title: String?
    let callId: String?
    let callType: String?
    let userName: String?
    let receiverId: String?
    
}
