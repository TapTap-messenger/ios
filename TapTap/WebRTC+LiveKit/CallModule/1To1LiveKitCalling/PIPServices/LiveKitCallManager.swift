//
//  LiveKitCallManager.swift
//  TapTap
//
//  Created by cqlm2 on 26/02/26.
//

import Foundation

final class LiveKitCallManager {

    static let shared = LiveKitCallManager()
    private init() {}

    @Published private(set) var isLiveKitCallActive: Bool = false
    var callId: String?

    func startLiveKitCall(callId: String) {
        self.callId = callId
        isLiveKitCallActive = true
    }

    func endLiveKitCall() {
        callId = nil
        isLiveKitCallActive = false
    }
}

