//
//  WebRtcGroupCall+Helper.swift
//  TapTap
//
//  Created by cqlm2 on 19/01/26.
//

import Foundation
import UIKit
import AVFoundation

extension WebRtcGroupCallVC {
    
    @MainActor
    func endGroupSession(sendLeaveSignal: Bool, dismissUI: Bool, reason: String) {
        guard !hasEndedSession else { return }
        hasEndedSession = true
        
        Task {
            await room?.disconnect()
            room = nil
        }
        
        if sendLeaveSignal {
            groupCallVM.leaveGroupCall(callId: callId, userId: "\(Store.userDetails?.id ?? 0)", reason: reason)
        }
        
        UIApplication.shared.isIdleTimerDisabled = false
        bombSoundEffect?.stop()
        GroupCallManager.shared.endGroupCall()
        GroupPIPManager.shared.groupVC = nil
        GroupPIPManager.shared.destroy()
        
        guard dismissUI else { return }
        CallInvitationService.shared().dismissCallView()
        dismiss(animated: true)
    }
    
    @MainActor
    func playRingTone() {
        guard let path = Bundle.main.path(forResource: ringtone, ofType: nil) else {
            return
        }
        let url = URL(fileURLWithPath: path)
        
        do {
            bombSoundEffect = try AVAudioPlayer(contentsOf: url)
            bombSoundEffect?.numberOfLoops = -1
            bombSoundEffect?.prepareToPlay()
            bombSoundEffect?.volume = 1.0
            bombSoundEffect?.play()
        } catch {
            print("Could not load ringtone: \(error.localizedDescription)")
        }
    }
    
    @objc func handleAppDidBecomeActive() {
        print("App became active")

        guard GroupPIPManager.shared.isActive else { return }
        
        // Stop PiP first
        GroupPIPManager.shared.stop()
        // Restoration is handled in the PiP delegate (`willStopPictureInPicture`).
    }
    
    
    @objc func handleAppForeground() {
        print("App came to foreground")
        
        guard let room = self.room else { return }
        
        Task { @MainActor in
            //  Refresh participants
            await self.setParticipants()
            
            //  Rebind local preview if video call
            if self.callMode == .video {
                self.setupLocalPreview()
            }
            
            //  Force collection reload (important)
            self.remoteUserCollVw.reloadData()
            
            //  Force layout update
            self.remoteUserCollVw.layoutIfNeeded()
            
            //  Re-enable video rendering
            self.reComputeVideoViewEnabled()
        }
    }
    
    
    @objc func handleWillResignActive() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in //+ 0.3
            GroupPIPManager.shared.groupVC = self
            
            if !GroupPIPManager.shared.isActive {
                GroupPIPManager.shared.start()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                   // self.dismiss(animated: false)
                }
            }
        }
    }
    
    @objc func handleHomePressEvent() {
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in // 0.3
            GroupPIPManager.shared.groupVC = self
            if !GroupPIPManager.shared.isActive {
                self.shouldDismissForPiPStart = true
                GroupPIPManager.shared.start()
            }
           
        }
    }
    
    @MainActor
    @objc func applicationTerminate() {
        SocketIOManager.sharedInstance.leaveGroupCallEmitter(callId: callId, userId: "\(Store.userDetails?.id ?? 0)")
        endGroupSession(sendLeaveSignal: true, dismissUI: false, reason: "disconnect")
    }

    
    @objc func handleDrag(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        
        guard let draggedView = gesture.view else { return }
        
        draggedView.center = CGPoint(
            x: draggedView.center.x + translation.x,
            y: draggedView.center.y + translation.y
        )
        
        // Reset translation to avoid exponential movement
        gesture.setTranslation(.zero, in: view)
        
        // snap to edges when drag ends
        if gesture.state == .ended {
            snapToEdges(draggedView)
        }
    }
    
    func snapToEdges(_ view: UIView) {
        let screenWidth = self.view.bounds.width
        let finalX: CGFloat
        
        if view.center.x < screenWidth / 2 {
            // Snap left
            finalX = view.frame.width / 2 + 10
        } else {
            // Snap right
            finalX = screenWidth - view.frame.width / 2 - 10
        }
        
        UIView.animate(withDuration: 0.25) {
            view.center = CGPoint(x: finalX, y: view.center.y)
        }
    }

    @MainActor
     func updateLayoutForParticipants() {
        
//        if callMode == .audio {
//            localPreviewContainer.isHidden = true
//            localInfoVw.isHidden = true
//            self.groupInfoVw.isHidden = !remoteParticipants.isEmpty
//            return
//        }
        
         
         videoBtn.isEnabled = !remoteParticipants.isEmpty
         videoBtn.alpha = remoteParticipants.isEmpty ? 0.5 : 1.0
         localPreviewContainer.backgroundColor = (!remoteParticipants.isEmpty) ? AppColors.walletBgColor.value : UIColor.darkGray
         
        localPreviewContainer.isHidden = false
         
         switchCameraBtn.isHidden = remoteParticipants.isEmpty || callMode == .audio
        if remoteParticipants.isEmpty {
            self.localPreviewContainer.isUserInteractionEnabled = false
            self.localPreviewContainer.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
        } else {
            self.localPreviewContainer.isUserInteractionEnabled = true
            self.localPreviewContainer.snp.remakeConstraints { make in
                make.width.equalTo(120)
                make.height.equalTo(180)
                make.top.equalToSuperview().offset(50)
                make.trailing.equalToSuperview().offset(-20)
            }
        }
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    func checkAudioRoutes() {
        let route = AudioRouteManager.shared.currentRoute()
        
        switch route {
        case .speaker:
            speakerBtn.setBackgroundImage(UIImage(named: "SpeakerOn"), for: .normal)
            
        case .receiver:
            speakerBtn.setBackgroundImage(UIImage(named: "callEarpiece"), for: .normal)
            
        case .bluetooth:
            speakerBtn.setBackgroundImage(UIImage(named: "bluetooth-66"), for: .normal)
        }
    }
    
    @MainActor
    @objc func audioRouteChanged(_ notification: Notification) {
        audioRouteWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            checkAudioRoutes()
            showSpeakerOptions()
        }
        audioRouteWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
    }
    
    func enableSpeaker() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.overrideOutputAudioPort(.speaker)
            try session.setActive(true)
        } catch {
            print("Enable speaker failed:", error)
        }
    }
    
    
    func disableSpeaker() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.overrideOutputAudioPort(.none) // back to receiver
            try session.setActive(true)
        } catch {
            print("Disable speaker failed:", error)
        }
    }
    
    
    func configureAudioSessionForAudioCall() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playAndRecord,
                mode: .voiceChat,
                options: [.allowBluetoothHFP]
            )
            try session.setActive(true)
            try session.overrideOutputAudioPort(.none)
        } catch {
            print("Audio session error:", error)
        }
    }


    func showSpeakerOptions() {
        
        let routes = AudioRouteManager.shared.availableRoutes(callMode: callMode)
        let current = AudioRouteManager.shared.currentRoute()
        
        let actions = routes.map { route -> UIAction in
            
            let title: String
            let image: UIImage?
            
            switch route {
            case .speaker:
                title = "Speaker"
                image = UIImage(systemName: "speaker.wave.2.fill")
                
            case .receiver:
                title = "iPhone"
                image = UIImage(systemName: "iphone")
                
            case .bluetooth(let name):
                title = name
                image = UIImage(named: "bluetooth-2")
            }
            
            return UIAction(
                title: title,
                image: image,
                state: route == current ? .on : .off
            ) { _ in
                AudioRouteManager.shared.switchTo(route)
            }
        }
        
        let menu = UIMenu(title: "", children: actions)
        speakerBtn.menu = menu
        speakerBtn.showsMenuAsPrimaryAction = true
    }
    
}
