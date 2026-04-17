//
//  RTMServices.swift
//  TapTap
//
//  Created by cqlm2 on 05/08/25.
//

//
//  RTMServices.swift
//  TapTap
//
//  Created by cqlm2 on 05/08/25.
//

import Foundation
import AgoraRtmKit
import CallKit

final class RTMServices: NSObject {
    
    // MARK: - Singleton Instance
    static let shared = RTMServices()
    
    // MARK: - Properties
    private(set) var rtmKit: AgoraRtmKit?
    private(set) var callKit: AgoraRtmCallKit?
    private(set) var isRtmLogin = false
    private(set) var localInvitation : AgoraRtmLocalInvitation?
    var channelId : String?
    var agoraRtmDelegate: AgoraRtmDelegate?
    var agoraRtmCallDelegate: AgoraRtmCallDelegate?
    var callerId = ""
    
    var isInCall = false
   
    private override init() {
        super.init()
        initializeRTM()
    }
    
    // MARK: - Initialize Agora RTM
    private func initializeRTM() {
        rtmKit = AgoraRtmKit(appId: agoraAppId, delegate: self)
        callKit = rtmKit?.getRtmCall()
        callKit?.callDelegate = self
    }
    
    
    func getRtmToken(onSuccess: @escaping ((String?)->())) {
        WebService.service(.getRtmToken, service: .get, showHud: false) { [weak self] (model: RtmTokenModel, data, any ) in
            guard let _ = self else { return }
            onSuccess(model.body?.rtmToken)
        }
    }
    
    // MARK: - Login/Logout
    func loginRTM(token: String, completion: @escaping (Bool) -> Void) {
        guard let rtmKit = rtmKit else {
            print("RTMKit is not initialized.")
            completion(false)
            return
        }

        guard !isRtmLogin else {
            print("Already logged in")
            completion(true)
            return
        }

        let userId = Store.userDetails?.id?.description ?? ""
        rtmKit.login(byToken: token, user: userId) { [weak self] errorCode in
            switch errorCode {
            case .ok:
                self?.isRtmLogin = true
                completion(true)
            case .tokenExpired:
                self?.handleTokenExpiration { success in
                    completion(success)
                }
            default:
                self?.isRtmLogin = false
                completion(false)
            }
            print("RTMKit login status: \(errorCode.rawValue)")
        }
    }
    
    
    private func handleTokenExpiration(completion: @escaping (Bool) -> Void) {
        getRtmToken { [weak self] token in
            guard let self = self else { return }
            self.loginRTM(token: token ?? "") { success in
                self.isRtmLogin = success
                completion(success)
            }
        }
    }

    
    func logoutRTM() {
        rtmKit?.logout { [weak self] _ in
            guard let self = self else { return }
            self.isRtmLogin = false
        }
    }
    
    // MARK: - Send Message
    func sendMessage(message: [String: Any], toPeer: String, completion: @escaping (Bool) -> Void) {
        
        guard let rtmKit = rtmKit else {
            print("RTMKit is not initialized.")
            completion(false)
            return
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: message),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            completion(false)
            return
        }
        
        let rtmMessage = AgoraRtmMessage(text: jsonString)
        rtmKit.send(rtmMessage, toPeer: toPeer) { error in
            
            completion(error == .ok)
        }
    }
}

// MARK: - Invitation Management
extension RTMServices {
    
    // Send Call Invitation
    // When sending invitation
    func sendInvitation(to calleeId: String, channel: String, isVideo: Bool, onSuccess: @escaping((Result<Bool, Error>) -> ())) {
        let localInvi = AgoraRtmLocalInvitation(calleeId: calleeId)
        localInvitation = localInvi
        localInvitation?.content = isVideo ? "video_call" : "voice_call"
        localInvitation?.channelId = channel
           
        callKit?.send(localInvi) { [weak self] errorCode in
            // Cancel timeout handler if invitation is sent successfully
            if errorCode == .ok {
                NSObject.cancelPreviousPerformRequests(withTarget: self as Any)
                self?.channelId = channel
                onSuccess(.success(true))
            } else {
                onSuccess(.failure(NSError(domain: "Failed to send invitation", code: 400, userInfo: [NSLocalizedDescriptionKey: errorCode])))
            }
        }
    }
    
    // Cancel Current Invitation
    func cancelCurrentInvitation() {
        guard let invitation = localInvitation else { return }
        
        callKit?.cancel(invitation) { [weak self] (errorCode) in
            if errorCode == .ok {
                print("Invitation canceled successfully")
                self?.localInvitation = nil
            } else {
                print("Failed to cancel invitation: \(errorCode.rawValue)")
            }
        }
    }
}

// MARK: - Call Handling
extension RTMServices: AgoraRtmCallDelegate {
    
    // Handle Incoming Call Invitation
    func rtmCallKit(_ callKit: AgoraRtmCallKit, remoteInvitationReceived remoteInvitation: AgoraRtmRemoteInvitation) {
        print("Received invitation from\(remoteInvitation.callerId)")
        print("isInCall status in remoteInvitationReceived is --------",isInCall)
        if isInCall && remoteInvitation.callerId != callerId {
            // Refuse the call if the user is busy
            print("rejectIncomingCall called in remoteInvitationReceived --------")
            rejectIncomingCall(remoteInvitation)
            return
        }
        
        
        // Accept the incoming call if the user is not in a call
        //  acceptIncomingCall(remoteInvitation)
        
    }
    
    
    // Remote Invitation Canceled
    func rtmCallKit(_ callKit: AgoraRtmCallKit, remoteInvitationCanceled remoteInvitation: AgoraRtmRemoteInvitation) {
        print("Invitation canceled by \(remoteInvitation.callerId)")
        agoraRtmCallDelegate?.rtmCallKit?(callKit, remoteInvitationCanceled: remoteInvitation)
    }
    
    
    func rtmCallKit(_ callKit: AgoraRtmCallKit, remoteInvitationRefused remoteInvitation: AgoraRtmRemoteInvitation) {
        print("remoteInvitationRefused \(remoteInvitation.description)")
        agoraRtmCallDelegate?.rtmCallKit?(callKit, remoteInvitationRefused: remoteInvitation)
    }
    
    func rtmCallKit(_ callKit: AgoraRtmCallKit, remoteInvitationFailure remoteInvitation: AgoraRtmRemoteInvitation, errorCode: AgoraRtmRemoteInvitationErrorCode) {
        print("remoteInvitationFailure \(remoteInvitation.description) with error \(errorCode.rawValue)")
        agoraRtmCallDelegate?.rtmCallKit?(callKit, remoteInvitationFailure: remoteInvitation, errorCode: errorCode)
    }
    
    
    
    
    func rtmCallKit(_ callKit: AgoraRtmCallKit, remoteInvitationAccepted remoteInvitation: AgoraRtmRemoteInvitation) {
        print("remoteInvitationRefused \(remoteInvitation.description)")
        agoraRtmCallDelegate?.rtmCallKit?(callKit, remoteInvitationAccepted: remoteInvitation)
    }
    
    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationReceivedByPeer localInvitation: AgoraRtmLocalInvitation) {
        print("localInvitationReceivedByPeer \(localInvitation.description)")
        agoraRtmCallDelegate?.rtmCallKit?(callKit, localInvitationReceivedByPeer: localInvitation)
    }
    
    // Call Invitation Accepted by Remote User
    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationAccepted localInvitation: AgoraRtmLocalInvitation, withResponse response: String?) {
        print("Invitation accepted by \(localInvitation.calleeId)")
        agoraRtmCallDelegate?.rtmCallKit?(callKit, localInvitationAccepted: localInvitation, withResponse: response)
    }
    
    // Local Invitation Refused
    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationRefused localInvitation: AgoraRtmLocalInvitation, withResponse response: String?) {
        print("Invitation refused by \(localInvitation.calleeId)")
        self.localInvitation = nil
        agoraRtmCallDelegate?.rtmCallKit?(callKit, localInvitationRefused: localInvitation, withResponse: response)
    }
    
    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationFailure localInvitation: AgoraRtmLocalInvitation, errorCode: AgoraRtmLocalInvitationErrorCode) {
        print("localInvitation Failure \(localInvitation.description) with error \(errorCode.rawValue)")
        self.localInvitation = nil
        agoraRtmCallDelegate?.rtmCallKit?(callKit, localInvitationFailure: localInvitation, errorCode: errorCode)
    }
    
    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationCanceled localInvitation: AgoraRtmLocalInvitation) {
        print("localInvitation Canceled \(localInvitation.description)")
        self.localInvitation = nil
        agoraRtmCallDelegate?.rtmCallKit?(callKit, localInvitationCanceled: localInvitation)
    }
    
    
}

// MARK: - Call Actions
extension RTMServices {
    
    // Accept Incoming Call
    func acceptIncomingCall(_ remoteInvitation: AgoraRtmRemoteInvitation) {
        guard !isInCall else {
            print("Already in a call, rejecting new invitation")
            rejectIncomingCall(remoteInvitation)
            return
        }
        
        callKit?.accept(remoteInvitation) { [weak self] errorCode in
            if errorCode == .ok {
                print("Accepted invitation successfully")
                // No need to set isInCall here as it's already set
            } else {
                print("Failed to accept invitation: \(errorCode.rawValue)")
                // Attempt to reject since accept failed
                self?.rejectIncomingCall(remoteInvitation)
            }
        }
    }
    
    // Reject Incoming Call
    func rejectIncomingCall(_ remoteInvitation: AgoraRtmRemoteInvitation) {
        callKit?.refuse(remoteInvitation) { (errorCode) in
            if errorCode == .ok {
                print("Rejected invitation successfully")
            } else {
                print("Failed to reject invitation: \(errorCode.rawValue)")
            }
        }
    }
}

// MARK: - RTM Delegate
extension RTMServices: AgoraRtmDelegate {
    
    // Connection State Changed
    func rtmKit(_ kit: AgoraRtmKit,
                connectionStateChanged state: AgoraRtmConnectionState,
                reason: AgoraRtmConnectionChangeReason) {
        

        agoraRtmDelegate?.rtmKit?(kit, connectionStateChanged: state, reason: reason)
        
        switch state {
        case .connected:
            isRtmLogin = true
        case .disconnected, .aborted:
            isRtmLogin = false
        default:
            break
        }
        
        if reason == .tokenExpired {
            handleTokenExpiration { success in
                if success {
                    print("Token refreshed + re-login success")
                } else {
                    print("Token refresh failed")
                    self.isRtmLogin = false
                }
            }
        }
    }

    
    
    // Peers Online Status Changed
    func rtmKit(_ kit: AgoraRtmKit, peersOnlineStatusChanged onlineStatus: [AgoraRtmPeerOnlineStatus]) {
        agoraRtmDelegate?.rtmKit?(kit, peersOnlineStatusChanged: onlineStatus)
    }
    
    // Message Received
    func rtmKit(_ kit: AgoraRtmKit, messageReceived message: AgoraRtmMessage, fromPeer peerId: String) {
        print("Received message from in RTM-Services\(peerId)")
        agoraRtmDelegate?.rtmKit?(kit, messageReceived: message, fromPeer: peerId)
    }
}
