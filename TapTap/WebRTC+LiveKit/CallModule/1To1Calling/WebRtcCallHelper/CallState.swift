//
//  CallState.swift
//  TapTap
//
//  Created by cqlm2 on 12/12/25.
//

import Foundation


enum WebRtcCallState: String, Codable {
    case idle
    case outgoing
    case ringing
    case connected
    case disconnected
}

enum WebRtcCallType: String, Codable {
    case audio
    case video
}

enum LiveKitCallMode: String {
    case video
    case audio
}

