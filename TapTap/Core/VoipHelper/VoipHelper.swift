//
//  VoipHelper.swift
//  TapTap
//
//  Created by cqlm2 on 05/08/25.
//

import Foundation
import UIKit
import PushKit
import AgoraRtmKit
import CallKit

extension AppDelegate : PKPushRegistryDelegate {
    
    // Register for VoIP notification
    func voipRegistration() {
        let voipRegistry = PKPushRegistry(queue: .main)
        voipRegistry.delegate = self
        voipRegistry.desiredPushTypes = [PKPushType.voIP]
    }
    
    // Handle updated push credentials
    func pushRegistry(_ registry: PKPushRegistry, didUpdate credentials: PKPushCredentials, for type: PKPushType) {
        let Token = credentials.token.map { String(format: "%02x", $0) }.joined()
        Store.pushKitToken = Token
    }
    
    func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
        print("pushRegistry:didInvalidatePushTokenForType:")
        Store.pushKitToken = "simulator/error"
    }
    
    // Handle incoming pushes
    func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        
        guard type == .voIP else {
                completion()
                return
            }
        
        print("voIP-----",payload.dictionaryPayload)
        guard let body = payload.dictionaryPayload["data"] as? [String: Any] else {
            completion()
            return
        }
       
        
        self.dataUser = body
        let isVideoCall = (dataUser["callType"] as? String) == "video"
        
        let callId = body["callId"] as? String ?? UUID().uuidString

        let uuid: UUID
        if let existingUUID = callUUIDMap[callId] {
            uuid = existingUUID   // reuse
        } else {
            uuid = UUID()
            callUUIDMap[callId] = uuid
        }
        
        let handle = dataUser["userName"] as? String ?? "Unknown"
        
        if let code = body["code"] as? String, code == "23" {
            if let uuid = callUUIDMap[callId] {
                self.providerDelegate.reportTheCallerEndCall(uuid: uuid)
                callUUIDMap.removeValue(forKey: callId)
            }
           // endCurrentCall()
            completion()
            return
        }
        
        reportIncomingCall(uuid: uuid, handle: handle, hasVideo: isVideoCall)
        completion()
    }
    
    func endCurrentCall() {
        guard let call = callManager.calls.first else { return }
        callManager.end(call: call)
    }
    
    private func reportIncomingCall(uuid: UUID, handle: String, hasVideo: Bool) {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: dataUser, options: [])
            let callData = try JSONDecoder().decode(LiveKitIncomingCallModel.self, from: jsonData)
            
            if AppCallManager.shared.isCallActive {
                SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: callData.callId ?? "", to: (callData.userId ?? ""), status: "busy")
                
                return
            }
                        
            self.providerDelegate.reportIncomingCall(uuid: uuid,
                                                     handle: handle,
                                                     hasVideo: hasVideo,
                                                     callingData: callData) { error in
                if let error = error {
                    print("Error reporting call: \(error)")
                }
            }
            
        } catch {
            print("Error decoding call data: \(error)")
        }
    }
 
}

