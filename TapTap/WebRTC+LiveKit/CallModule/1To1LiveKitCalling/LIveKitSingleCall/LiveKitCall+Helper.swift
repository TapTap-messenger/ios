//
//  LiveKitCall+Helper.swift
//  TapTap
//
//  Created by cqlm2 on 24/02/26.
//

import Foundation
import UIKit
import AVFoundation

extension LiveKitCallVC {
    
    @MainActor
    func endLiveKitSession(sendLeaveSignal: Bool, dismissUI: Bool) {
        guard !hasEndedSession else { return }
        hasEndedSession = true
        
        Task {
            await room?.disconnect()
            room = nil
        }
        
        if sendLeaveSignal {
            callingVM.leaveOneToOneCall(callId: self.callId, invitedUserIds: invitedUserIds.map({$0}))
        }
        
        UIApplication.shared.isIdleTimerDisabled = false
        bombSoundEffect?.stop()
        
        if !initiater, let call = AppDelegate.shared.callManager.calls.first {
            AppDelegate.shared.callManager.end(call: call)
        }
        
        LiveKitCallManager.shared.endLiveKitCall()
        LiveKitPIPManager.shared.callVC = nil
        LiveKitPIPManager.shared.destroy()
        
        guard dismissUI else { return }
        CallInvitationService.shared().dismissCallView()
        dismiss(animated: true)
    }
    
    @MainActor
    func playRingTone() {
        
        guard let path = Bundle.main.path(forResource: "dialar.mp3", ofType: nil) else {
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
    
    
    @objc func handleWillResignActive() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in //+ 0.3
            LiveKitPIPManager.shared.callVC = self
            print("LiveKitPIPManager.shared.isActive--",LiveKitPIPManager.shared.isActive)
            if !LiveKitPIPManager.shared.isActive {
                LiveKitPIPManager.shared.start()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                   // self.dismiss(animated: false)
                }
            }
        }
    }
    
    
    
    
    @objc func handleAppDidBecomeActive() {
        print("App became active")

        guard LiveKitPIPManager.shared.isActive else { return }
        
        // Stop PiP first
        LiveKitPIPManager.shared.stop()
        // Restoration is handled in `willStopPictureInPicture()` via the PiP delegate.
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
    
    @objc func handleHomePressEvent() {
       
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in //+ 0.3
            LiveKitPIPManager.shared.callVC = self
            if !LiveKitPIPManager.shared.isActive {
                self.shouldDismissForPiPStart = true
                LiveKitPIPManager.shared.start()
            }
        }
    }
    
    @MainActor
    @objc func applicationTerminate() {
        if initiater && !isCallConnected {
            handleCallLog() // Missed call
        }
        endLiveKitSession(sendLeaveSignal: true, dismissUI: false)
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
        
        // if callMode == .audio {
        
        //localPreviewContainer.isHidden = false
        // localInfoVw.isHidden = false
        // return
        // }
        
        videoBtn.isEnabled = !remoteParticipants.isEmpty
        videoBtn.alpha = remoteParticipants.isEmpty ? 0.5 : 1.0
        
        
        localPreviewContainer.backgroundColor = (!remoteParticipants.isEmpty) ? AppColors.walletBgColor.value : UIColor.darkGray //&& callMode == .audio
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
            self.checkAudioRoutes()
            self.showSpeakerOptions()
        }
        
        audioRouteWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
    }
    
    func enableSpeaker() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setPreferredInput(nil)
            try session.overrideOutputAudioPort(.speaker)
            //try session.setActive(true)
        } catch {
            print("Enable speaker failed:", error)
        }
    }
    
    
    func disableSpeaker() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setPreferredInput(nil)
            try session.overrideOutputAudioPort(.none)
            // try session.setActive(true)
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
        } catch {
            print("Audio session error:", error)
        }
    }
    
    
    func configureAudioSessionForVideoCall() {
        do {
            let session = AVAudioSession.sharedInstance()
            
            try session.setCategory(
                .playAndRecord,
                mode: .videoChat,
                options: [.allowBluetoothHFP, .defaultToSpeaker]
            )
            
            try session.setActive(true)
            
            // Force speaker
            try session.overrideOutputAudioPort(.speaker)
            
        } catch {
            print("Audio session error:", error)
        }
    }
    
    func showSpeakerOptions() {
        
        let routes = AudioRouteManager.shared.availableRoutes(callMode: callMode)
        let current = AudioRouteManager.shared.currentRoute()
        
        let isBluetoothConnected = AVAudioSession.sharedInstance().currentRoute.outputs.contains {
            [.bluetoothHFP, .bluetoothA2DP, .bluetoothLE].contains($0.portType)
        }
        
        let actions = routes.map { route -> UIAction in
            
            let title: String
            let image: UIImage?
            var attributes: UIMenuElement.Attributes = []
            
            switch route {
            case .speaker:
                title = "Speaker"
                image = UIImage(systemName: "speaker.wave.2.fill")
                
            case .receiver:
                title = "iPhone"
                image = UIImage(systemName: "iphone")
                if isBluetoothConnected {
                    attributes = [.disabled]
                }
                
            case .bluetooth(let name):
                title = name
                image = UIImage(named: "bluetooth-2")
            }
            
            return UIAction(
                title: title,
                image: image,
                identifier: nil,
                attributes: attributes,
                state: route == current ? .on : .off
            ) { _ in
                
                if route == .receiver && isBluetoothConnected {
                    print("Disconnect Bluetooth to use iPhone receiver")
                    return
                }
                AudioRouteManager.shared.switchTo(route)
            }
        }
        
        let menu = UIMenu(title: "", children: actions)
        speakerBtn.menu = menu
        speakerBtn.showsMenuAsPrimaryAction = true
    }
    
    
    
}

extension LiveKitCallVC {
    
    func acceptOneToOneCall(callId: String) {
        self.callingVM.acceptOneToOneCall(callId: callId)
    }
    
    func bindViewModel() {
        self.callingVM.$acceptCallState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleAcceptCallState(state)
            }.store(in: &cancellables)
    }
    
    
    func handleAcceptCallState(_ state: AppState<CallBody>) {
        switch state {
            
        case .loading:
            self.showLoadingIndicator()
        case .success(let response):
            self.hideLoadingIndicator()
            guard let liveKitUrl = response?.liveKitUrl, let liveKitToken =  response?.liveKitToken else {
                endLiveKitSession(sendLeaveSignal: false, dismissUI: true)
                return
            }
            self.liveKitURL = liveKitUrl
            self.liveKitToken = liveKitToken
            self.connectLiveKit()
            
        case .failure:
            self.hideLoadingIndicator()
            endLiveKitSession(sendLeaveSignal: false, dismissUI: true)
            
            
        default: break
            
        }
    }
    
    func startWaveAnimation(view: UIImageView) {
        
        view.layer.removeAllAnimations()
        
        let animation = CABasicAnimation(keyPath: "transform.scale.y")
        animation.fromValue = 0.5
        animation.toValue = 1.0
        animation.duration = 0.4
        animation.autoreverses = true
        animation.repeatCount = .infinity
        
        view.layer.add(animation, forKey: "equalizer")
    }
    
    func stopWaveAnimation(view: UIImageView) {
        view.layer.removeAllAnimations()
        view.transform = .identity
    }
    
    
}

class WaveformView: UIView {
    
    private var bars: [UIView] = []
    var barCount: Int = 18 {
        didSet {
            rebuildBars()
        }
    }
    
    var barColor: UIColor? = AppColors.yellowNew.value {
        didSet {
            updateBarColors()
        }
    }
    
    private func rebuildBars() {
        
        // remove old bars
        bars.forEach { $0.removeFromSuperview() }
        bars.removeAll()
        
        setupBars()
        setNeedsLayout()
    }
    
    private func updateBarColors() {
        for bar in bars {
            bar.backgroundColor = barColor
        }
    }
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBars()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupBars()
    }
    
    private func setupBars() {
        let barWidth: CGFloat = 3
        let spacing: CGFloat = 3
        
        for i in 0..<barCount {
            let bar = UIView()
            bar.backgroundColor = barColor
            bar.layer.cornerRadius = 1.5
            
            let x = CGFloat(i) * (barWidth + spacing)
            bar.frame = CGRect(x: x, y: 0, width: barWidth, height: 4)
            
            addSubview(bar)
            bars.append(bar)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let barWidth: CGFloat = 3
        let spacing: CGFloat = 3
        
        let totalWidth = CGFloat(bars.count) * barWidth +
        CGFloat(bars.count - 1) * spacing
        
        let startX = (bounds.width - totalWidth) / 2   //  CENTER
        
        for (i, bar) in bars.enumerated() {
            let x = startX + CGFloat(i) * (barWidth + spacing)
            
            bar.frame.origin.x = x
            bar.center.y = bounds.height / 2
        }
    }
}

extension WaveformView {
    
    func update(audioLevel: Float) {
        
        let level = max(0.01, CGFloat(audioLevel))
        let boosted = pow(level, 0.5) * 1.8
        
        let mid = CGFloat(bars.count - 1) / 2.0
        
        for (index, bar) in bars.enumerated() {
            
            // 🔥 distance from center
            let distance = abs(CGFloat(index) - mid) / mid
            
            // center bars taller, edges smaller
            let baseShape = 1.0 - (distance * 0.7)
            
            // slight randomness for natural feel
            let random = CGFloat.random(in: 0.85...1.2)
            
            let height = max(6, boosted * bounds.height * baseShape * random)
            
            UIView.animate(withDuration: 0.1,
                           delay: Double(index) * 0.01,
                           options: [.curveEaseOut, .allowUserInteraction],
                           animations: {
                
                bar.bounds.size.height = height
                bar.center.y = self.bounds.height / 2
                
            }, completion: nil)
        }
    }
    
    func navigateToHome() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let sceneDelegate = windowScene.delegate as? SceneDelegate,
              let window = sceneDelegate.window else { return }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let tabBarVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as? TabBarVC
        tabBarVC?.selectedIndex = 1
        window.rootViewController = tabBarVC
        window.makeKeyAndVisible()
    }
    
    
}
