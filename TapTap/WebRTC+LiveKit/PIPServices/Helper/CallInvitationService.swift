//
//  CallInvitationService.swift
//  TapTap
//
//  Created by cqlm2 on 09/12/25.
//

import Foundation
import UIKit

class CallInvitationService {
    
    private static var sharedInstance: CallInvitationService?
    private let storyboard = UIStoryboard(name: "Main", bundle: nil)
    private let groupStoryboard = UIStoryboard(name: "GroupChat", bundle: nil)
    
    weak var callVC: UIViewController?
    
    static func shared() -> CallInvitationService {
        if sharedInstance == nil {
            sharedInstance = CallInvitationService()
        }
        return sharedInstance!
    }

    func showCallView(callId: String, peerUserId: String, callerName: String, callerImage: String, callType: WebRtcCallType, isIncoming: Bool) {
        guard let vc = storyboard.instantiateViewController(withIdentifier: "WebRTCVideoCallVC") as? WebRTCVideoCallVC else {
            return
        }
        vc.callId = callId
        vc.peerUserId = peerUserId
        vc.callerName = callerName
        vc.callerImage = callerImage
        vc.callType = callType
        vc.isIncoming = isIncoming
        vc.modalPresentationStyle = .fullScreen
        currentViewController()?.present(vc, animated: true, completion: nil)
        self.callVC = vc
    }

    func showCallViewLiveKit(callType: LiveKitCallMode, initiater: Bool, liveKitURL: String, liveKitToken: String, callId: String, otherUserId: Int, otherUserName: String, otherUserImage: String) {
        guard let vc = groupStoryboard.instantiateViewController(withIdentifier: "LiveKitCallVC") as? LiveKitCallVC else {
            return
        }
        vc.otherUserName = otherUserName
        vc.otherUserImage = otherUserImage
        vc.otherUserId = otherUserId
        vc.callId = callId
        vc.liveKitURL = liveKitURL
        vc.liveKitToken = liveKitToken
        vc.callMode = callType
        vc.initiater = initiater
        vc.participantIds.insert(otherUserId)
        vc.modalPresentationStyle = .fullScreen        
        
        currentViewController()?.present(vc, animated: true, completion: nil)
        self.callVC = vc
    }
    
    
    func showGroupCallView(liveKitURL: String, liveKitToken: String, groupName: String, groupImgUrl: String, callMode: String,callId: String, initiater: Bool) {
        guard let vc = groupStoryboard.instantiateViewController(withIdentifier: "WebRtcGroupCallVC") as? WebRtcGroupCallVC else {
            return
        }
        vc.callId = callId
        vc.initiater = initiater
        vc.groupImgUrl = groupImgUrl
        vc.groupName = groupName
        vc.liveKitURL = liveKitURL
        vc.liveKitToken = liveKitToken
        vc.callMode = callMode == "video" ? .video : .audio
        vc.modalPresentationStyle = .fullScreen
        currentViewController()?.present(vc, animated: true, completion: nil)
        self.callVC = vc
    }
    
    
    func dismissCallView() {
        guard let callVC = callVC else {
            return
        }
        callVC.dismiss(animated: true) {
            if callVC.isKind(of: LiveKitCallVC.self) {
                currentViewController()?.navigationController?.popToRootViewController(animated: false)
            }
            
        }
        self.callVC = nil
    }
}
