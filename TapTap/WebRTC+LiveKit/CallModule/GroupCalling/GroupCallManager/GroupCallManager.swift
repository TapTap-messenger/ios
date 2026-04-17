//
//  GroupCallManager.swift
//  TapTap
//
//  Created by cqlm2 on 15/01/26.
//

import Foundation

final class GroupCallManager {

    static let shared = GroupCallManager()
    private init() {}

    func startGroupCall(callId: String) {
        AppCallManager.shared.startCall(type: .group, callId: callId)
    }

    func endGroupCall() {
        AppCallManager.shared.endCall()
    }
}
