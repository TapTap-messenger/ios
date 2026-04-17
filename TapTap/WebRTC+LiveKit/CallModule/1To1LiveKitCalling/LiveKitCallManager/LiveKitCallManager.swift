//
//  LiveKitCallManager.swift
//  TapTap
//
//  Created by cqlm2 on 02/03/26.
//

import Foundation
import Combine
import UIKit

enum CallType {
    case none
    case group
    case liveKit
}

final class AppCallManager {

    static let shared = AppCallManager()
    private var observers: [NSObjectProtocol] = []
    
    private init() {
        let center = NotificationCenter.default
        observers.append(
            center.addObserver(
                forName: UIApplication.didBecomeActiveNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.clearStaleActiveCallIfNeeded(context: "didBecomeActive")
            }
        )
    }

    @Published private(set) var activeCall: CallType = .none
    var callId: String?

    var isCallActive: Bool {
        return activeCall != .none
    }

    func startCall(type: CallType, callId: String?) {
        self.callId = callId
        activeCall = type
    }

    func endCall() {
        callId = nil
        activeCall = .none
        print("AppCallManager endCall called",AppCallManager.shared.isCallActive)
    
    }
    
    /// Clears stale in-memory busy state when no real call surfaces exist.
    /// This prevents users from getting stuck in "busy" after interrupted calls.
    func clearStaleActiveCallIfNeeded(context: String) {
        let clearIfNeeded = {
            guard self.activeCall != .none else { return }
            
            let hasCallKitCall = !AppDelegate.shared.callManager.calls.isEmpty
            let currentVC = currentViewController()
            let hasLiveKitVC = (currentVC is LiveKitCallVC) || (currentVC is WebRtcGroupCallVC)
            let hasPiP = LiveKitPIPManager.shared.isActive || GroupPIPManager.shared.isActive
            
            guard !hasCallKitCall, !hasLiveKitVC, !hasPiP else { return }
            
            print("AppCallManager clearing stale call state [\(context)]")
            self.endCall()
        }
        
        if Thread.isMainThread {
            clearIfNeeded()
        } else {
            DispatchQueue.main.sync {
                clearIfNeeded()
            }
        }
    }
}

final class LiveKitCallManager {

    static let shared = LiveKitCallManager()
    private init() {}

    func startLiveKitCall(callId: String) {
        AppCallManager.shared.startCall(type: .liveKit, callId: callId)
    }

    func endLiveKitCall() {
        AppCallManager.shared.endCall()
    }
}
