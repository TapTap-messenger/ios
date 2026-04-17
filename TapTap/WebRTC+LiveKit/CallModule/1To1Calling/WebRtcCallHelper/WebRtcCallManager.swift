//
//  WebRtcCallManager.swift
//  TapTap
//

import Foundation
import WebRTC
import Combine
import UIKit


class WebRtcCallManager: ObservableObject {
    
    static let shared = WebRtcCallManager()
    
    @Published private(set) var callState: WebRtcCallState = .idle
    @Published var isInPipMode: Bool = false
    
    private var activeSession: CallSession?
    var webRtcClient: WebRtcClient?
    
    private var pendingOfferSdp: String?
    private var pendingIce: [RTCIceCandidate] = []
    
    private var inCallUIVisible = false
    private var acceptRequested = false
    private var isAnswering = false
    
    var onOfferReadyToAnswer: (() -> Void)?
    
    private var callStartTime: TimeInterval = 0
    
    private init() {}
    
    // MARK: - Remote accept
    func onRemoteAcceptStatus(status: String) {
        if status == "accept", callState == .outgoing {
            print("📤 Remote accepted → creating OFFER")
            webRtcClient?.createOffer()
        }
    }
    
    // MARK: - OUTGOING
    func createOutgoingSession(peerId: String, type: WebRtcCallType) -> String {
        let callId = UUID().uuidString
        
        activeSession = CallSession(
            callId: callId,
            type: type,
            participants: [
                CallParticipant(userId: getMyUserId()),
                CallParticipant(userId: peerId)
            ],
            state: .outgoing
        )
        
        callState = .outgoing
        return callId
    }
    
   // func startOutgoingCall(peerId: String, callType: WebRtcCallType,
     //                      localView: RTCVideoRenderer,
//                           remoteView: RTCVideoRenderer) {
//        
//        webRtcClient = createClient(type: callType, peerId: peerId, localView: localView, remoteView: remoteView)
//        webRtcClient?.start()
//        print("📤 Creating OFFER")
//        webRtcClient?.createOffer()
//    }
    
    // MARK: - INCOMING
    func createIncomingSession(callId: String, fromUserId: String, type: WebRtcCallType) {
        activeSession = CallSession(
            callId: callId,
            type: type,
            participants: [
                CallParticipant(userId: fromUserId),
                CallParticipant(userId: getMyUserId())
            ],
            state: .ringing
        )
        
        callState = .ringing
    }
    
    func storeIncomingOffer(sdp: String) {
        if pendingOfferSdp != nil {
            print("⚠️ Duplicate OFFER ignored")
            return
        }
        
        pendingOfferSdp = sdp
        print("📩 Offer received")
        
        if inCallUIVisible && !isAnswering {
            print("🚀 UI visible → answering now")
            onOfferReadyToAnswer?()
        }
    }
    
    // MARK: - ANSWER
//    func answerIncomingCall(localView: RTCVideoRenderer, remoteView: RTCVideoRenderer) {
//        guard !isAnswering else { return }
//        guard let offer = pendingOfferSdp else {
//            print("⏳ Offer not ready yet")
//            return
//        }
//        guard let session = activeSession else { return }
//        let callerId = session.participants.first!.userId
//        
//        isAnswering = true
//        
//        if webRtcClient == nil {
//            webRtcClient = WebRtcClient(
//                callType: session.type,
//                localUserId: getMyUserId(),
//                remoteUserId: callerId,
//                callId: session.callId,
//                localRenderer: localView,
//                remoteRenderer: remoteView,
//                onConnected: {
//                    self.markCallConnectedOnce()
//                    self.callState = .connected
//                },
//                onDisconnected: {
//                    self.endCall(reason: "pc_disconnected")
//                }
//            )
//            webRtcClient?.start()
//        }
//        
//        print("🚀 Setting OFFER → creating ANSWER")
//        webRtcClient?.setRemoteOfferAndAnswer(offerSdp: offer)
//        pendingOfferSdp = nil
//    }
    
    // MARK: - SOCKET → WEBRTC
    func handleRemoteAnswer(sdp: String) {
        webRtcClient?.setRemoteAnswer(answerSdp: sdp)
    }
    
    func handleRemoteIce(json: [String: Any]) {
        guard let sdpMid = json["sdpMid"] as? String,
              let sdpMLineIndex = json["sdpMLineIndex"] as? Int,
              let candidateString = json["candidate"] as? String else { return }
        
        let candidate = RTCIceCandidate(sdp: candidateString, sdpMLineIndex: Int32(sdpMLineIndex), sdpMid: sdpMid)
        
        if webRtcClient == nil {
            pendingIce.append(candidate)
        } else {
            webRtcClient?.addIce(candidate: candidate)
        }
    }
    
    // MARK: - CLIENT CREATION
    private func createClient(type: WebRtcCallType, peerId: String,
                              localView: RTCVideoRenderer,
                              remoteView: RTCVideoRenderer) -> WebRtcClient {
        return WebRtcClient(
            callType: type,
            localUserId: getMyUserId(),
            remoteUserId: peerId,
            callId: activeSession!.callId,
            localRenderer: localView,
            remoteRenderer: remoteView,
            onConnected: {
                self.markCallConnectedOnce()
                self.callState = .connected
            },
            onDisconnected: {
                self.endCall(reason: "pc_disconnected")
            }
        )
    }
    
    // MARK: - HANG UP / END
    func hangUp() {
        endCall(reason: "user_end")
    }
    
    
    
    
    func endCall(reason: String) {
        if callState == .disconnected { return }
        print("🛑 Ending call: \(reason)")
        
        webRtcClient?.releaseResources()
        webRtcClient = nil
        isInCall = false
        callState = .disconnected
        activeSession = nil
        pendingOfferSdp = nil
        pendingIce.removeAll()
        acceptRequested = false
        isAnswering = false
        onOfferReadyToAnswer = nil
        resetCallTimer()
        
        print("✅ CallManager cleaned")
    }
    
    // MARK: - CONTROLS
    func setLocalMute(_ mute: Bool) {
        webRtcClient?.mute(mute)
    }
    
    func setLocalVideo(_ enable: Bool) {
        webRtcClient?.enableVideo(enable)
    }
    
    func switchCamera() {
        webRtcClient?.switchCamera()
       
    }
    
    func enableSpeaker(isEnable: Bool) {
        
        if isEnable {
            webRtcClient?.speakerOn()
        } else {
            webRtcClient?.speakerOff()
        }
        
    }
    
    func markInCallUIVisible(_ visible: Bool) {
        inCallUIVisible = visible
    }
    
    func isInCallUIVisible() -> Bool { return inCallUIVisible }
    func isInCallState() -> Bool { return callState == .connected }
    var isInCall: Bool = false
    // MARK: - TIMER
    func markCallConnectedOnce() {
        if callStartTime == 0 {
            callStartTime = Date().timeIntervalSince1970
            print("⏱ Call timer started at \(callStartTime)")
        }
    }
    
    func getCallStartTime() -> TimeInterval { return callStartTime }
    private func resetCallTimer() { callStartTime = 0 }
    
    // MARK: - Helper
    private func getMyUserId() -> String {
        return String(Store.userDetails?.id ?? 0)
    }
}
