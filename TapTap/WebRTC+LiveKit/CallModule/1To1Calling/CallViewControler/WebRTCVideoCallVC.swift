//
//  WebRTCVideoCallVC.swift
//  TapTap
//
//  Created by cqlm2 on 08/12/25.
//

import UIKit
import AVKit
import SnapKit
import AVFAudio
import MBProgressHUD
import WebRTC
import Combine

class WebRTCVideoCallVC: UIViewController {
    
    @IBOutlet weak var remoteContainer: UIView!
    @IBOutlet weak var micButton: UIButton!
    @IBOutlet weak var localContainer: UIView!
    @IBOutlet weak var btnCamera: UIButton!
    @IBOutlet weak var pipBtn: UIButton!
    @IBOutlet weak var mainContainer: UIView!
    @IBOutlet weak var controlContainer : UIView!
    @IBOutlet weak var statusViewBeforeConnected: UIView!
    @IBOutlet weak var personImageContainerView: UIView!
    @IBOutlet weak var personImageView: UIImageView!
    @IBOutlet weak var ringingLabel: UILabel!
    @IBOutlet weak var audioWaveImgVw: UIImageView!
    @IBOutlet weak var contactPersonNameLabel: UILabel!
    @IBOutlet weak var localUserAudioCallVw: UIView!
    @IBOutlet weak var localUserImgVw: UIImageView!
    @IBOutlet weak var btnSpeaker: UIButton!
    @IBOutlet weak var btnVideoPause: UIButton!
    
    //MARK: - Variables
    let rippleLayer = CAShapeLayer()
    let ringtone = "dialar.mp3"
    var bombSoundEffect: AVAudioPlayer?
    var callId: String = ""
    var peerUserId: String = ""
    var callerName: String = ""
    var callerImage: String = ""
    var callType: WebRtcCallType = .audio  // audio / video
    var isIncoming: Bool = false
    var isMuted = false
    var isSpeakerOn = false
    var isVideoOn = false
    private var isRippleAdded = false
    private var callTimer: Timer?
    private var seconds = 0
    private var cancellables = Set<AnyCancellable>()
   // private var localRenderer: RTCMTLVideoView?
    //private var remoteRenderer: RTCMTLVideoView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        pipBtn.isUserInteractionEnabled = false
        setUI()
        setCallingUI()
        showSpeakerOptions()
        if SocketIOManager.sharedInstance.isConnected() {
            self.setupWebRTC()
            self.activateListners()
        } else {
            SocketIOManager.sharedInstance.connectMySocket()
            SocketIOManager.sharedInstance.connect_user_listen {
                self.setupWebRTC()
                self.activateListners()
            }
        }
        
        UIApplication.shared.isIdleTimerDisabled = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        WebRtcCallManager.shared.markInCallUIVisible(true)
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !isRippleAdded else { return }
        
        addRippleToCallIcon(diameterOffset: 40.0, opacity: 0.6)
        addRippleToCallIcon(diameterOffset: 75.0, opacity: 0.4)
        addRippleToCallIcon(diameterOffset: 110.0, opacity: 0.2)
        
        isRippleAdded = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        WebRtcCallManager.shared.markInCallUIVisible(false)
    }
    
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        callTimer?.invalidate()
        callTimer = nil
        bombSoundEffect?.stop()
    }
    
    
    @IBAction func minimizeWindow(_ sender: UIButton) {
       DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [self] in
            PictureInPictureManager.shared.callVC = self
            PictureInPictureManager.shared.startPip()
            self.dismiss(animated: false)
        }
    }
    
    @IBAction func pauseVideo(_ sender: UIButton) {
        isVideoOn.toggle()
        WebRtcCallManager.shared.setLocalVideo(isVideoOn)
        sender.isSelected = !sender.isSelected
        localUserAudioCallVw.isHidden = isVideoOn
        let status = isVideoOn ? "video" : "audio"
        btnCamera.isHidden = !isVideoOn
        SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: self.callId, to: peerUserId, status: status)
        
        if callType == .audio && isVideoOn {
            self.localContainer.isHidden = false
            self.callType = .video
        }
        
        
    }
    
    @IBAction func actionMuteButton(_ sender: UIButton) {
        isMuted.toggle()
        WebRtcCallManager.shared.setLocalMute(isMuted)
        sender.isSelected = !sender.isSelected
    }
    
    
    @IBAction func enableDisableSpeaker(_ sender : UIButton) {
    }
    
    @IBAction func actionHangUpButton(_ sender: UIButton) {
        sender.isEnabled = false
        UIApplication.shared.isIdleTimerDisabled = false
        
        SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: self.callId, to: peerUserId, status: "end")
        
        // End call locally
        endCallCleanup()
        if isIncoming {
            if AppDelegate.shared.callManager.calls.count > 0 {
                let call = AppDelegate.shared.callManager.calls[0]
                AppDelegate.shared.callManager.end(call: call)
            }
        }
        
        WebRtcCallManager.shared.hangUp()
        PictureInPictureManager.shared.callVC = nil
        PictureInPictureManager.shared.destroy()
        CallInvitationService.shared().dismissCallView()
        dismiss(animated: true)
        
    }
    
    @IBAction func actionCamera(_ sender: UIButton) {
        
        WebRtcCallManager.shared.switchCamera()
    }
    
    @objc func handleCallStatusNotification(_ notification: Notification) {
        if let _ = notification.userInfo {
            UIApplication.shared.isIdleTimerDisabled = false
            
            SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: self.callId, to: peerUserId, status: "end")
            
            // End call locally
            endCallCleanup()
            if isIncoming {
                if AppDelegate.shared.callManager.calls.count > 0 {
                    let call = AppDelegate.shared.callManager.calls[0]
                    AppDelegate.shared.callManager.end(call: call)
                }
            }
            
            WebRtcCallManager.shared.hangUp()
            PictureInPictureManager.shared.callVC = nil
            PictureInPictureManager.shared.destroy()
            CallInvitationService.shared().dismissCallView()
            dismiss(animated: true)
        }
    }
    
}

extension WebRTCVideoCallVC {
    
    func setUI() {
        self.isVideoOn = self.callType == .video ? true : false
        self.btnVideoPause.isUserInteractionEnabled = true
        
        if self.callType == .audio {
            self.btnVideoPause.isSelected = true
            self.remoteContainer.isHidden = true
            self.localContainer.isHidden = true
        } else {
            self.btnVideoPause.isSelected = false
            self.remoteContainer.isHidden = false
            self.localContainer.isHidden = false
        }
        
    }
    
    func setupWebRTC() {
        
        // Initialize renderers based on call type
        WebRtcCallManager.shared.isInCall = true
        
        let local = RTCMTLVideoView()
        local.videoContentMode = .scaleAspectFill
        embedView(local, into: localContainer)
       // localRenderer = local
        
        let remote = RTCMTLVideoView()
        remote.videoContentMode = .scaleAspectFill
        embedView(remote, into: remoteContainer)
     //   remoteRenderer = remote
        handleIncomingOrOutgoing()
        
    }
    
    private func embedView(_ view: UIView, into containerView: UIView) {
        containerView.addSubview(view)
        view.translatesAutoresizingMaskIntoConstraints = false
        containerView.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "H:|[view]|",
                                                                    options: [],
                                                                    metrics: nil,
                                                                    views: ["view":view]))
        
        containerView.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|[view]|",
                                                                    options: [],
                                                                    metrics: nil,
                                                                    views: ["view":view]))
        containerView.layoutIfNeeded()
    }
    
    private func setCallingUI() {
        localUserImgVw.layer.cornerRadius =  localUserImgVw.frame.height / 2
        localUserImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
        btnSpeaker.showsMenuAsPrimaryAction = true
        self.contactPersonNameLabel.text = self.callerName
        self.personImageView.imageLoad3(imageUrl: (self.callerImage))
        if !isIncoming {
            self.ringingLabel.text = "Calling..."
            DispatchQueue.main.async {
                self.playRingTone()
            }
        } else {
            self.ringingLabel.text = "Connecting..."
        }
        
        
        NotificationCenter.default.addObserver(self,selector: #selector(audioRouteChanged(_:)),name: AVAudioSession.routeChangeNotification,object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleHomePressEvent), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleCallStatusNotification(_:)), name: Notification.Name("CallStatusNotification"), object: nil)
        
        //let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleDrag(_:)))
        // localContainer.addGestureRecognizer(panGesture)
        // localContainer.isUserInteractionEnabled = true
    }
    
    
    private func handleIncomingOrOutgoing() {
        
       // guard let localRenderer = self.localRenderer, let remoteRenderer = self.remoteRenderer else {
       //     print("handleIncomingOrOutgoing renderer error")
      //      return
      //  }
        
        if !isIncoming {
          //  WebRtcCallManager.shared.startOutgoingCall(peerId: peerUserId, callType: callType, localView: localRenderer, remoteView: remoteRenderer)
        }
        
//        WebRtcCallManager.shared.onOfferReadyToAnswer = {
//            WebRtcCallManager.shared.answerIncomingCall(localView: localRenderer, remoteView: remoteRenderer)
//        }
        
        
        PictureInPictureManager.shared.delegate = self
        PictureInPictureManager.shared.placeHolderName = self.callerName
        PictureInPictureManager.shared.setupPip(sourceView: self.view)
        
        // Listen for call state changes
        WebRtcCallManager.shared.$callState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                
                switch state {
                case .idle:
                    self.ringingLabel.text = ""
                case .outgoing:
                    self.ringingLabel.text = "Calling..."
                case .ringing:
                    self.ringingLabel.text = "Ringing..."
                    if !self.isIncoming {
                        self.playRingTone()
                    }
                case .connected:
                    self.ringingLabel.text = "Connected..."
                    self.bombSoundEffect?.stop()
                    self.stopRippleEffect()
                    self.startCallTimer()
                    self.btnVideoPause.isHidden = false
                    self.btnCamera.isHidden = self.callType == .audio
                    self.btnSpeaker.isHidden = false
                    if self.callType == .audio {
                        showOnlyAudioView()
                    } else {
                        hideOnlyAudioView()
                    }
                case .disconnected:
                    self.ringingLabel.text = "Disconnected..."
                    self.endCallCleanup()
                }
            }
            .store(in: &cancellables)
    }
    
    
    private func startCallTimer() {
        callTimer?.invalidate()
        seconds = 0
        callTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
    }
    
    private func endCallCleanup() {
        callTimer?.invalidate()
        callTimer = nil
        bombSoundEffect?.stop()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            PictureInPictureManager.shared.callVC = nil
            PictureInPictureManager.shared.destroy()
            self.dismiss(animated: true)
        }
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
        
        // Optional: snap to edges when drag ends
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
    
    @objc func handleHomePressEvent() {
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [self] in
//            if PictureInPictureManager.shared.callVC == nil,
//               PictureInPictureManager.shared.isActive {
//                PictureInPictureManager.shared.callVC = self
//                self.dismiss(animated: false)
//            }
//        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [self] in
             PictureInPictureManager.shared.callVC = self
             PictureInPictureManager.shared.startPip()
             self.dismiss(animated: false)
         }
        
    }
    
    private func showOnlyAudioView() {
        self.addBlur(view: self.remoteContainer)
        statusViewBeforeConnected.isHidden = false
        self.ringingLabel.isHidden = false
        self.audioWaveImgVw.isHidden = false
    }
    
    private func hideOnlyAudioView() {
        self.removeBlur(view: self.remoteContainer)
        statusViewBeforeConnected.isHidden = true
    }
    
    private func addRippleToCallIcon(diameterOffset: CGFloat, opacity: Float) {
        statusViewBeforeConnected.isHidden = false
        self.audioWaveImgVw.isHidden = true
        guard personImageContainerView.bounds.width > 0 else { return }
        
        let diameter = personImageContainerView.bounds.width
        let maxDiameter = diameter + diameterOffset
        let scale = maxDiameter / diameter
        
        rippleLayer.frame = personImageContainerView.bounds
        rippleLayer.path = UIBezierPath(ovalIn: CGRect(origin: .zero, size: personImageContainerView.bounds.size)).cgPath
        rippleLayer.fillColor = UIColor.white.cgColor
        rippleLayer.opacity = opacity
        
        personImageContainerView.layer.addSublayer(rippleLayer)
        
        let animation = CABasicAnimation(keyPath: "transform.scale")
        animation.fromValue = 1.0
        animation.toValue = scale
        animation.duration = 1.0
        animation.repeatCount = .infinity
        animation.autoreverses = true
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        rippleLayer.add(animation, forKey: "ripple")
    }
    
    
    private func stopRippleEffect() {
        pipBtn.isUserInteractionEnabled = true
        statusViewBeforeConnected.isHidden = true
        rippleLayer.removeFromSuperlayer()
    }
    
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
    
    @objc func updateTimer() {
        seconds += 1
        self.ringingLabel.text = self.timeString(time: seconds)
    }
    
    
    func timeString(time: Int) -> String {
        let hours = (time) / 3600
        let minutes = (time) / 60 % 60
        let seconds = (time) % 60
        return String(format:"%02i:%02i:%02i", hours, minutes, seconds)
    }
    
    private func addBlur(view: UIView, style: UIBlurEffect.Style = .light) {
        if view.subviews.contains(where: { $0 is UIVisualEffectView }) { return }
        let blurEffect = UIBlurEffect(style: style)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.frame = view.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(blurView)
    }
    
    
    private func removeBlur(view: UIView) {
        DispatchQueue.main.async {
            view.subviews
                .filter { $0 is UIVisualEffectView }
                .forEach { $0.removeFromSuperview() }
        }
    }
    
    
}

extension WebRTCVideoCallVC {
    
    private func activateListners() {
        
        if isIncoming {
            SocketIOManager.sharedInstance.callStatusWebRtcEmtr(callId: self.callId, to: peerUserId, status: "accept")
        }
        
        self.receiveCallOfferWebRtc()
        self.receiveCallCandidateWebRtc()
        self.receiveAnswerWebRtc()
        self.acceptRejectStatusWebRtc()
    }
    
    private func receiveCallOfferWebRtc() {
        SocketIOManager.sharedInstance.receiveOfferWebRtcListener { result in
            switch result {
            case .success(let json):
                print("receiveOfferWebRtcListener---", json)
                if (json["callId"] as? String) == self.callId {
                    let sdp = json["sdp"] as? String ?? ""
                    DispatchQueue.main.async {
                        WebRtcCallManager.shared.storeIncomingOffer(sdp: sdp)
                        
                    }
                }
            case .failure(let error):
                print("receiveOfferWebRtcListener",error.localizedDescription)
            }
        }
    }
    
    
    private func receiveCallCandidateWebRtc() {
        SocketIOManager.sharedInstance.receiveCandidateWebRtcListener { result in
            switch result {
            case .success(let json):
                print("receiveCandidateWebRtcListener---", json)
                if (json["callId"] as? String) == self.callId {
                    DispatchQueue.main.async {
                        WebRtcCallManager.shared.handleRemoteIce(json: json)
                    }
                }
            case .failure(let error):
                print("receiveCandidateWebRtcListener", error.localizedDescription)
            }
        }
    }
    
    
    private func receiveAnswerWebRtc() {
        SocketIOManager.sharedInstance.receiveAnswerWebRtcListener { result in
            switch result {
            case .success(let json):
                print("receiveAnswerWebRtcListener---", json)
                if (json["callId"] as? String) == self.callId {
                    let sdp = json["sdp"] as? String ?? ""
                    DispatchQueue.main.async {
                        WebRtcCallManager.shared.handleRemoteAnswer(sdp: sdp)
                    }
                    
                }
            case .failure(let error):
                print("receiveAnswerWebRtcListener", error.localizedDescription)
            }
        }
    }
    
    private func acceptRejectStatusWebRtc() {
        SocketIOManager.sharedInstance.acceptRejectStatusWebRtcListener { result in
            switch result {
            case .success(let json):
                print("acceptRejectStatusWebRtcListener success----", json)
                
                if (json["callId"] as? String) == self.callId {
                    let status = json["status"] as? String ?? ""
                    self.handleCallStatus(status)
                }
            case .failure(let error):
                print("acceptRejectStatusWebRtcListener", error.localizedDescription)
            }
        }
    }
    
    private func handleCallStatus(_ status: String) {
        
        switch status {
        case "video" :
            self.hideOnlyAudioView()
            self.showSpeakerOptions()
            self.remoteContainer.isHidden = false
        case "audio":
            self.showOnlyAudioView()
            self.showSpeakerOptions()
            self.remoteContainer.isHidden = true
        case "accept":
            WebRtcCallManager.shared.onRemoteAcceptStatus(status: status)
        case "reject", "end", "busy":
            
            if isIncoming {
                if AppDelegate.shared.callManager.calls.count > 0 {
                    let call = AppDelegate.shared.callManager.calls[0]
                    AppDelegate.shared.callManager.end(call: call)
                }
            }
            
            WebRtcCallManager.shared.hangUp()
            PictureInPictureManager.shared.callVC = nil
            PictureInPictureManager.shared.destroy()
            CallInvitationService.shared().dismissCallView()
            dismiss(animated: true)
            
            let busyMsg = NSLocalizedString("User is busy on another call", comment: "")
            let callEndMsg = NSLocalizedString("Call ended", comment: "")
            let alertMsg = status == "busy" ? busyMsg : callEndMsg
            CommonUtilities.shared.showToast(message: alertMsg, color: AppColors.yellowNew.value,textColor: .black)
            
        default:
            break
        }
    }
    
}


extension WebRTCVideoCallVC {
    
    func checkAudioRoutes() {
        let route = AVAudioSession.sharedInstance().currentRoute
        
        if route.outputs.contains(where: { $0.portType == .bluetoothHFP || $0.portType == .bluetoothA2DP }) {
            btnSpeaker.setBackgroundImage(UIImage(named: "bluetooth-66"), for: .normal)
        } else if route.outputs.contains(where: { $0.portType == .builtInSpeaker }) {
            btnSpeaker.setBackgroundImage(UIImage(named: "SpeakerOn"), for: .normal)
        } else {
            btnSpeaker.setBackgroundImage(UIImage(named: "SpeakerOff"), for: .normal)
        }
    }
    
    @objc func audioRouteChanged(_ notification: Notification) {
        checkAudioRoutes()
        showSpeakerOptions()
    }
    
    private func showSpeakerOptions() {
        let audioSession = AVAudioSession.sharedInstance()
        var menuChildren = [UIAction]()
        
        // Always check for available Bluetooth routes
        let availableInputs = audioSession.availableInputs ?? []
        let currentRoute = audioSession.currentRoute
        
        // Add Bluetooth options if available
        for input in availableInputs {
            if input.portType == .bluetoothA2DP || input.portType == .bluetoothHFP || input.portType == .bluetoothLE {
                let bluetooth = UIAction(title: input.portName,
                                         image: UIImage(named: "bluetooth-2")) { _ in
                    
                    try? audioSession.setPreferredInput(input)
                    WebRtcCallManager.shared.enableSpeaker(isEnable: false)
                }
                menuChildren.append(bluetooth)
            }
        }
        
        // Check current outputs for any connected Bluetooth devices
        for output in currentRoute.outputs where (output.portType == .bluetoothA2DP || output.portType == .bluetoothHFP || output.portType == .bluetoothLE) {
            // Only add if not already in menu
            if !menuChildren.contains(where: { $0.title == output.portName }) {
                let bluetooth = UIAction(title: output.portName,
                                         image: UIImage(named: "bluetooth-2")) { _ in
                    // No need to change anything if already connected
                    try? audioSession.setPreferredInput(output)
                    WebRtcCallManager.shared.enableSpeaker(isEnable: false)
                }
                menuChildren.append(bluetooth)
            }
        }
        
        
        // Speaker option for video / audio  calls
        let speaker = UIAction(title: "Speaker",
                               image: UIImage(systemName: "speaker.wave.2.fill")) { _ in
            WebRtcCallManager.shared.enableSpeaker(isEnable: true)
            
        }
        menuChildren.append(speaker)
        
        
        if callType == .audio {
            let hasBluetoothConnected = AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: {
                [.bluetoothA2DP, .bluetoothHFP, .bluetoothLE].contains($0.portType)
            })
            // iPhone receiver (earpiece) for audio calls
            let receiver = UIAction(title: "iPhone", image: UIImage(systemName: "iphone"),attributes: hasBluetoothConnected ? [.disabled] : []) { _ in
                
                WebRtcCallManager.shared.enableSpeaker(isEnable: false)
            }
            menuChildren.append(receiver)
        }
        
        let menu = UIMenu(title: "", children: menuChildren)
        btnSpeaker.menu = menu
        btnSpeaker.showsMenuAsPrimaryAction = true
    }
    
    
}

extension WebRTCVideoCallVC: PictureInPictureManagerDelegate {
    func willStopPictureInPicture() {
        if let meetingVC = PictureInPictureManager.shared.callVC,
           PictureInPictureManager.shared.isActive {
            PictureInPictureManager.shared.stopPiP()
            currentViewController()?.present(meetingVC, animated: false)
            PictureInPictureManager.shared.callVC = nil
        }
    }
}

