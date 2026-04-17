/// Copyright (c) 2019 Razeware LLC
///
/// Permission is hereby granted, free of charge, to any person obtaining a copy
/// of this software and associated documentation files (the "Software"), to deal
/// in the Software without restriction, including without limitation the rights
/// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
/// copies of the Software, and to permit persons to whom the Software is
/// furnished to do so, subject to the following conditions:
///
/// The above copyright notice and this permission notice shall be included in
/// all copies or substantial portions of the Software.
///
/// Notwithstanding the foregoing, you may not use, copy, modify, merge, publish,
/// distribute, sublicense, create a derivative work, and/or sell copies of the
/// Software in any work that is designed, intended, or marketed for pedagogical or
/// instructional purposes related to programming, coding, application development,
/// or information technology.  Permission for such use, copying, modification,
/// merger, publication, distribution, sublicensing, creation of derivative works,
/// or sale is expressly withheld.
///
/// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
/// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
/// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
/// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
/// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
/// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
/// THE SOFTWARE.

import AVFoundation
import CallKit
import UIKit
import AgoraRtmKit

class ProviderDelegate: NSObject {
    
    private let callManager: CallManager
    private let provider: CXProvider
    var callingData: LiveKitIncomingCallModel?
    private var shouldShowCallUI = false
    private var isPresentingCallUI = false
    
    
    init(callManager: CallManager) {
        self.callManager = callManager
        provider = CXProvider(configuration: ProviderDelegate.providerConfiguration)
        super.init()
        provider.setDelegate(self, queue: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(handleAppActive),name: UIApplication.didBecomeActiveNotification, object: nil)
        
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    
    @objc private func handleAppActive() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.presentCallUIIfNeeded()
        }
    }
    
    static var providerConfiguration: CXProviderConfiguration = {
        let providerConfiguration = CXProviderConfiguration.init()
        providerConfiguration.iconTemplateImageData = UIImage(named: "AppIcon")?.pngData()
        providerConfiguration.ringtoneSound = "incomingCall.mp3"
        providerConfiguration.supportsVideo = true
        providerConfiguration.maximumCallGroups = 1
        providerConfiguration.maximumCallsPerCallGroup = 1
        providerConfiguration.supportedHandleTypes = [.generic]
        return providerConfiguration
    }()
    
    func reportIncomingCall(uuid: UUID, handle: String, hasVideo: Bool = false, callingData: LiveKitIncomingCallModel, completion: ((Error?) -> Void)?) {
        
        if AppCallManager.shared.isCallActive {
            print("Already in a call. Incoming call will not be reported.")
            completion?(nil)
            return
        }
        
        
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .phoneNumber, value: handle)
        update.hasVideo = hasVideo
        self.callingData = callingData
        
        provider.reportNewIncomingCall(with: uuid, update: update) { error in
            if error == nil {
                let call = Call(uuid: uuid, handle: handle)
                self.callManager.add(call: call)
                
                if !SocketIOManager.sharedInstance.isConnected() {
                    SocketIOManager.sharedInstance.connectMySocket()
                }
                self.acceptRejectStatusWebRtc()
                
                // Start auto-reject timer
//                DispatchQueue.main.asyncAfter(deadline: .now() + 15) {
//                    if self.callManager.callWithUUID(uuid: uuid)?.state == .connecting {
//                        self.autoRejectCall(uuid: uuid)
//                    }
//                }
            }
            completion?(error)
        }
    }
    
    func reportTheCallerEndCall(uuid: UUID) {
        provider.reportCall(with: uuid, endedAt: Date(), reason: .remoteEnded)
    }
    
    
    private func acceptRejectStatusWebRtc() {
        SocketIOManager.sharedInstance.acceptRejectStatusWebRtcListener { result in
            switch result {
            case .success(let json):
                print("acceptRejectStatusWebRtcListener success----", json)
                
                if (json["callId"] as? String) == self.callingData?.callId ?? "" {
                    let status = json["status"] as? String ?? ""
                    if ["reject", "end", "busy"].contains(status) {
                        guard let call = self.callManager.calls.first else { return }
                        self.callManager.end(call: call)
                        print("VoIP call ended due to status = ",status)
                    }
                }
            case .failure(let error):
                print("acceptRejectStatusWebRtcListener", error.localizedDescription)
            }
        }
    }
    
    
}

// MARK: - CXProviderDelegate
extension ProviderDelegate: CXProviderDelegate {
    func providerDidReset(_ provider: CXProvider) {
        stopAudio()
        
        for call in callManager.calls {
            call.end()
        }
        
        callManager.removeAllCalls()
    }
    
    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        guard let call = callManager.callWithUUID(uuid: action.callUUID) else {
            action.fail()
            return
        }
        
        configureAudioSession()
        call.answer()
        action.fulfill()
        shouldShowCallUI = true
        
        if UIApplication.shared.applicationState == .active {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.presentCallUIIfNeeded()
            }
        }
        
        
    }
    
    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        startAudio()
    }
    
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        guard let call = callManager.callWithUUID(uuid: action.callUUID) else {
            action.fail()
            return
        }
        isPresentingCallUI = false
        stopAudio()
        call.end()
        rejectCall()
        callManager.remove(call: call)
        action.fulfill()
        
      //  self.sendMissedCallLog(toUserId: (self.callingData?.userId ?? ""), callTypeString: (self.callingData?.callType ?? ""), fromUserName: (self.callingData?.userName ?? ""), fromUserImage: (self.callingData?.userImage ?? ""))
        
        
    }
    
    func provider(_ provider: CXProvider, perform action: CXSetHeldCallAction) {
        guard let call = callManager.callWithUUID(uuid: action.callUUID) else {
            action.fail()
            return
        }
        
        call.state = action.isOnHold ? .held : .active
        
        if call.state == .held {
            stopAudio()
        } else {
            startAudio()
        }
        
        action.fulfill()
    }
    
    func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
        let call = Call(uuid: action.callUUID, outgoing: true,handle: action.handle.value)
        
        configureAudioSession()
        
        call.connectedStateChanged = { [weak self, weak call] in
            guard let self = self, let call = call else { return }
            
            if call.connectedState == .pending {
                self.provider.reportOutgoingCall(with: call.uuid, startedConnectingAt: nil)
            } else if call.connectedState == .complete {
                self.provider.reportOutgoingCall(with: call.uuid, connectedAt: nil)
            }
            
        }
        
        call.start { [weak self, weak call] success in
            guard let self = self, let call = call else { return }
            
            if success {
                action.fulfill()
                self.callManager.add(call: call)
            } else {
                action.fail()
            }
            
        }
        
    }
    
    private func autoRejectCall(uuid: UUID) {
        guard let call = callManager.callWithUUID(uuid: uuid) else { return }
        
        // Notify sender via RTM
        rejectCall()
        
        // End the call in CallKit
        let endCallAction = CXEndCallAction(call: uuid)
        let transaction = CXTransaction(action: endCallAction)
        let callController = CXCallController()
        
        callController.request(transaction) { error in
            if let error = error {
                print("Error ending call automatically: \(error.localizedDescription)")
            } else {
                print("Call auto-rejected due to timeout")
            }
        }
        
        // Remove from callManager
        callManager.remove(call: call)
    }
    
    
    
    private func rejectCall() {
        
        if SocketIOManager.sharedInstance.isConnected() {
            SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: self.callingData?.callId ?? "", to: (self.callingData?.userId ?? ""), status: "reject")
        } else {
            SocketIOManager.sharedInstance.connectMySocket()
            SocketIOManager.sharedInstance.connect_user_listen {
                SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: self.callingData?.callId ?? "", to: (self.callingData?.userId ?? ""), status: "reject")
            }
        }
    }
    
    
    private func presentCallUIIfNeeded() {
        guard shouldShowCallUI, !isPresentingCallUI, UIApplication.shared.applicationState == .active, callingData != nil else { return }
        
        shouldShowCallUI = false
        isPresentingCallUI = true
        
        goToVideoVC()
    }
    
    
    
    private func goToVideoVC() {
        DispatchQueue.main.async {
            guard let callingData = self.callingData else { return }
            
            let userImage = (self.callingData?.userImage ?? "").contains("http") ? (self.callingData?.userImage ?? "") : (userImageURL+(self.callingData?.userImage ?? ""))
            
            CallInvitationService.shared().showCallViewLiveKit(callType: callingData.callType == "video" ? .video : .audio, initiater: false, liveKitURL: callingData.liveKitUrl ?? "", liveKitToken: callingData.liveKitToken ?? "", callId: callingData.callId ?? "", otherUserId: Int(self.callingData?.userId ?? "") ?? 0,otherUserName: (self.callingData?.userName ?? ""), otherUserImage: (userImage))
            
            
        //    WebRtcCallManager.shared.createIncomingSession(callId: self.callingData?.callId ?? "", fromUserId: String(self.callingData?.receiverId ?? 0),type: self.callingData?.callType == "video" ? .video : .audio)
          //  CallInvitationService.shared().showCallView(callId: self.callingData?.callId ?? "", peerUserId: String(self.callingData?.receiverId ?? 0), callerName: "", callerImage: userImageURL + (""), callType: self.callingData?.callType == "video" ? .video : .audio, isIncoming: true)
        }
    }
    
    
}
