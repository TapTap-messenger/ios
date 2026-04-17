////
////  VideoCallVC.swift
////  TapTap
////
////  Created by CQL on 31/10/23.
////
//
import UIKit
import AVKit
import SnapKit
import AgoraRtmKit
//import AgoraRtcKit
import AVFAudio
import MBProgressHUD
//
//
class VideoCallVC: UIViewController {
    
    //MARK: - Outlets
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
    @IBOutlet weak var switchCallBtn: UIButton!
    
    //MARK: - Variables
    let rippleLayer = CAShapeLayer()
    var userImgUrl : String?
    var callDurationTime: String?
    var token : String?
    let ringtone = "dialar.mp3"
    var bombSoundEffect: AVAudioPlayer?
    var dataModel : CallToUserModel?
    var callCutCallBack: (()->())?
    var isCallSwitched = false
    var pipController: AVPictureInPictureController?
    var backgroundTask: UIBackgroundTaskIdentifier = .invalid
  //  var rtcService: CustomViewCallService!
    var isStartCalling = false
    var timer : Timer?
    var second = 0
    var callStatusWorkItem: DispatchWorkItem?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        pipBtn.isUserInteractionEnabled = false
        pipBtn.isUserInteractionEnabled = false
       // setCallingUI()
        NotificationCenter.default.post(name:Notification.Name("videoCallStatus"), object: ["videoCallStatus":true])
        NotificationCenter.default.addObserver(self, selector: #selector(handleCallStatusNotification(_:)), name: Notification.Name("CallStatusNotification"), object: nil)
        //NotificationCenter.default.addObserver(self,
                    //                           selector: #selector(audioRouteChanged(_:)),
                   //                            name: AVAudioSession.routeChangeNotification,
                     //                          object: nil)
       // addRippleToCallIcon(diameterOffset: 40.0, opacity: 0.6)
       // addRippleToCallIcon(diameterOffset: 75.0, opacity: 0.4)
        //addRippleToCallIcon(diameterOffset: 110.0, opacity: 0.2)
        //switchCallType(needChannelUpdate: false)
        
    }

    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard let pipController = pipController else { return }
        pipController.stopPictureInPicture()
        
    }
    
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        timer?.invalidate()
        timer = nil
        bombSoundEffect?.stop()
    }
    
    @objc func handleCallStatusNotification(_ notification: Notification) {
        if let _ = notification.userInfo {
          //  self.sendCallStatus(status :"3")
        }
    }
    
    @objc func appWillTerminate(_ sender: Notification){
    }
    
    @IBAction func minimizeWindow(_ sender: UIButton) {
        guard let pipController = pipController else { return }
        if pipController.isPictureInPictureActive {
            pipController.stopPictureInPicture()
        } else {
            pipController.startPictureInPicture()
        }
        
    }
    
    @IBAction func pauseVideo(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
       // rtcService.rtcEngine?.enableLocalVideo(!sender.isSelected)
        if dataModel?.callType == 1 {
            self.localContainer.isHidden = sender.isSelected
            self.btnCamera.isHidden = sender.isSelected
        } else {
            self.localUserAudioCallVw.isHidden = !sender.isSelected
        }
    }
    
    @IBAction func actionMuteButton(_ sender: UIButton) {
        sender.isSelected.toggle()
        //rtcService.rtcEngine?.muteLocalAudioStream(sender.isSelected)
    }
    
    
    @IBAction func switchVideoContainer(_ sender : UIButton) {
        
    }
    @IBAction func switchCallBtnAction(_ sender : UIButton) {
        
    }
    
    @IBAction func enableDisableSpeaker(_ sender : UIButton) {
       // sender.isSelected.toggle()
       // rtcService.rtcEngine?.setEnableSpeakerphone(sender.isSelected)
    }
    
    @IBAction func actionHangUpButton(_ sender: UIButton) {
        if Reachability.isConnectedToNetwork() {
            RTMServices.shared.isInCall = false
            RTMServices.shared.callerId = ""
      //      self.sendCallStatus(status :"3")
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
        }
       
    }
    
    @IBAction func actionCamera(_ sender: UIButton) {
        sender.isSelected.toggle()
       // rtcService.rtcEngine?.switchCamera()
    }
}
//
//extension VideoCallVC {
//    
//    func activateListners() {
//        let rtmService = RTMServices.shared
//        rtmService.agoraRtmDelegate = self
//        rtmService.agoraRtmCallDelegate = self
//        RTMServices.shared.isInCall = true
//        RTMServices.shared.callerId = Store.userDetails?.id == self.dataModel?.senderID ? (self.dataModel?.receiverID?.description ?? "") : (self.dataModel?.senderID?.description ?? "")
//        if (Store.userDetails?.id ?? 0) != (self.dataModel?.senderID ?? 0) {
//            self.sendCallStatus(status: "2")
//        }
//    }
//    
//    
//    private func handleCallSwitch(callType: Int) {
//        DispatchQueue.main.async {
//            MBProgressHUD.hide(for: self.view, animated: true)
//            
//        }
//        self.isCallSwitched = true
//        self.dataModel?.callType = callType
//        self.switchCallType(needChannelUpdate: true)
//    }
//    
//    private func handleCallStatus(status: String) {
//        DispatchQueue.main.async {
//            MBProgressHUD.hide(for: self.view, animated: true)
//        }
//        if status == "2" {
//            self.bombSoundEffect?.stop()
//            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: true)
//        } else if status == "3" ||  status == "4" ||  status == "5" {
//            self.bombSoundEffect?.stop()
//            self.removeVideoCallView()
//            let callEndMsg = status == "3" ? NSLocalizedString("Call ended", comment: "") : status == "4" ?  NSLocalizedString("Call rejected", comment: "") : NSLocalizedString("No response", comment: "")
//            CommonUtilities.shared.showToast(message: callEndMsg,color: AppColors.viewBGGrey.value,textColor: .white)
//        }
//    }
//    
//    func playRingTone() {
//        guard let path = Bundle.main.path(forResource: ringtone, ofType: nil) else {
//            return
//        }
//        let url = URL(fileURLWithPath: path)
//        
//        do {
//            bombSoundEffect = try AVAudioPlayer(contentsOf: url)
//            bombSoundEffect?.numberOfLoops = -1
//            bombSoundEffect?.prepareToPlay()
//            bombSoundEffect?.play()
//        } catch {
//            print("Could not load ringtone: \(error.localizedDescription)")
//        }
//    }
//    
//    @objc func updateTimer() {
//        second += 1
//        self.ringingLabel.text = self.timeString(time: second)
//    }
//    
//    func removeVideoCallView() {
//        RTMServices.shared.isInCall = false
//        RTMServices.shared.callerId = ""
//        self.rtcService.disable()
//        self.rtcService.leave()
//        self.isStartCalling = false
//        RTMServices.shared.cancelCurrentInvitation()
//        UIApplication.shared.isIdleTimerDisabled = false
//        self.pipController?.stopPictureInPicture()
//        if Store.userDetails?.id == self.dataModel?.receiverID {
//            if AppDelegate.shared.callManager.calls.count > 0 {
//                let call = AppDelegate.shared.callManager.calls[0]
//                AppDelegate.shared.callManager.end(call: call)
//                
//            }
//        }
//        NotificationCenter.default.post(name:Notification.Name("videoCallStatus"), object: ["videoCallStatus":false])
//        self.view.removeFromSuperview()
//    }
//    
//    
//    func timeString(time:Int) -> String {
//        let hours = (time) / 3600
//        let minutes = (time) / 60 % 60
//        let seconds = (time) % 60
//        return String(format:"%02i:%02i:%02i", hours, minutes, seconds)
//    }
//    
//    private func sendCallSwitch(status: Int) {
//        
//        let user2id = Store.userDetails?.id == self.dataModel?.senderID ? self.dataModel?.receiverID : self.dataModel?.senderID
//        let payload: [String: Any] = ["callType": status,"type":"call_switch"]
//        if RTMServices.shared.isRtmLogin {
//            RTMServices.shared.sendMessage(message: payload, toPeer: user2id?.description ?? "") { [weak self] error in
//                guard let self = self else { return }
//                    self.handleCallSwitch(callType: status)
//            }
//        } else {
//            RTMServices.shared.getRtmToken { [weak self] token in
//                guard let self = self else { return }
//                RTMServices.shared.loginRTM(token: token ?? "") { isLogin in
//                    RTMServices.shared.sendMessage(message: payload, toPeer: user2id?.description ?? "") { [weak self] error in
//                        guard let self = self else { return }
//                            self.handleCallSwitch(callType: status)
//                    }
//                }
//            }
//        }
//        
//    }
//    
//    
//    private func sendCallStatus(status : String) {
//        DispatchQueue.main.async {
//            MBProgressHUD.showAdded(to: self.view, animated: true)
//        }
//        
//        let user2id = Store.userDetails?.id == self.dataModel?.senderID ? self.dataModel?.receiverID : self.dataModel?.senderID
//        
//        if isStartCalling == false && status == "3" {
//            SocketIOManager.sharedInstance.cancelCallStatus(receiverId: user2id ?? 0)
//        }
//        
//        let payload: [String: Any] = ["status": status]
//        if RTMServices.shared.isRtmLogin {
//            RTMServices.shared.sendMessage(message: payload, toPeer: user2id?.description ?? "") { [weak self] error in
//                guard let self = self else { return }
//                    self.handleCallStatus(status: status)
//            }
//        } else {
//            RTMServices.shared.getRtmToken { [weak self] token in
//                guard let self = self else { return }
//                RTMServices.shared.loginRTM(token: token ?? "") { islogin in
//                    RTMServices.shared.sendMessage(message: payload, toPeer: user2id?.description ?? "") { [weak self] error in
//                        guard let self = self else { return }
//                            self.handleCallStatus(status: status)
//                    }
//                }
//            }
//        }
//        
//        
//    }
//    
//    
//    private func configPIPViewController() {
//        
//        do {
//            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, options: [.allowBluetooth, .allowBluetoothA2DP])
//            if self.dataModel?.callType == 2 {
//                 try? AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
//            }
//            try AVAudioSession.sharedInstance().setActive(true)
//        } catch {
//            print("Audio session setup error: \(error.localizedDescription)")
//        }
//        
//        
//        let videoCallViewController = AVPictureInPictureVideoCallViewController()
//        videoCallViewController.preferredContentSize = CGSize(width: 130, height: 160)
//        videoCallViewController.view.backgroundColor = .clear
//        videoCallViewController.modalPresentationStyle = .overFullScreen
//        
//        pipController = AVPictureInPictureController(contentSource: .init(activeVideoCallSourceView: mainContainer,
//                                                                          contentViewController: videoCallViewController))
//        pipController?.canStartPictureInPictureAutomaticallyFromInline = true
//        pipController?.delegate = self
//        pipController?.setValue(1, forKey: "controlsStyle")
//        
//    }
//    
//    private func setCallingUI() {
//        switchCallBtn.isHidden = true
//        localUserImgVw.layer.cornerRadius =  localUserImgVw.frame.height / 2
//        localUserImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
//        btnSpeaker.showsMenuAsPrimaryAction = true
//        if Store.userDetails?.id ?? 0 == (self.dataModel?.senderID ?? 0) {
//            self.ringingLabel.text = "Calling..."
//            self.personImageView.imageLoad3(imageUrl: (userImageURL)+(dataModel?.receiverImage ?? ""))
//            DispatchQueue.main.async {
//                self.playRingTone()
//            }
//            self.contactPersonNameLabel.text = self.dataModel?.receiverName ?? ""
//            
//        } else {
//            self.ringingLabel.text = "Connecting..."
//            self.personImageView.imageLoad3(imageUrl: (userImageURL)+(dataModel?.senderImage ?? ""))
//            self.contactPersonNameLabel.text = self.dataModel?.senderName ?? ""
//        }
//        
//        activateListners()
//    }
//    
//    private func showOnlyAudioView() {
//        self.addBlur(view: self.remoteContainer)
//        statusViewBeforeConnected.isHidden = false
//        self.ringingLabel.isHidden = true
//        self.audioWaveImgVw.isHidden = false
//    }
//    
//    private func hideOnlyAudioView() {
//        self.removeBlur(view: self.remoteContainer)
//        statusViewBeforeConnected.isHidden = true
//    }
//    
//    private func addRippleToCallIcon(diameterOffset: CGFloat, opacity: Double) {
//        
//        statusViewBeforeConnected.isHidden = false
//        self.audioWaveImgVw.isHidden = true
//        let duration: Double = 1.0
//        let diameter: CGFloat = self.personImageContainerView.bounds.width + 40
//        let maxDiameter = diameter + diameterOffset
//        let scale: CGFloat = maxDiameter / diameter
//        
//        rippleLayer.frame = self.personImageContainerView.bounds
//        let circlePath = UIBezierPath(ovalIn: CGRect(origin: .zero, size: self.personImageContainerView.bounds.size))
//        rippleLayer.path = circlePath.cgPath
//        rippleLayer.fillColor = UIColor.white.cgColor
//        rippleLayer.opacity = Float(opacity)
//        personImageContainerView.layer.addSublayer(rippleLayer)
//        
//        let animation = CABasicAnimation(keyPath: "transform.scale")
//        animation.duration = duration
//        animation.repeatCount = .infinity
//        animation.fromValue = CGAffineTransform.identity
//        animation.toValue = scale
//        animation.autoreverses = true
//        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
//        rippleLayer.add(animation, forKey: nil)
//    }
//    
//    private func stopRippleEffect() {
//        pipBtn.isUserInteractionEnabled = true
//        statusViewBeforeConnected.isHidden = true
//        rippleLayer.removeFromSuperlayer()
//        if AVPictureInPictureController.isPictureInPictureSupported() {
//            configPIPViewController()
//        }
//    }
//    
//    
//    private func stopRippleEffectForAudioCall() {
//        pipBtn.isUserInteractionEnabled = true
//        self.ringingLabel.text = callDurationTime
//        self.audioWaveImgVw.isHidden = false
//        rippleLayer.removeFromSuperlayer()
//        if AVPictureInPictureController.isPictureInPictureSupported() {
//            configPIPViewController()
//        }
//    }
//    
//    //    @objc private func handleEnterForeground() {
//    //        guard let pipController = pipController else { return }
//    //        if pipController.isPictureInPictureActive {
//    //            pipController.stopPictureInPicture()
//    //        }
//    //    }
//    //
//    //    @objc private func handleEnterBackground() {
//    //        guard let pipController = pipController else { return }
//    //        if !pipController.isPictureInPictureActive {
//    //            pipController.startPictureInPicture()
//    //        }
//    //    }
//    
//    private func startBackgroundTask() {
////        backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
////            self?.endBackgroundTask()
////        }
//    }
//    
//    private func endBackgroundTask() {
////        UIApplication.shared.endBackgroundTask(backgroundTask)
////        backgroundTask = .invalid
//    }
//    
//    private func addBlur(view: UIView,style: UIBlurEffect.Style = .light) {
//        if view.subviews.contains(where: { $0 is UIVisualEffectView }) { return }
//        let blurEffect = UIBlurEffect(style: style)
//        let blurView = UIVisualEffectView(effect: blurEffect)
//        blurView.frame = view.bounds
//        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
//        view.addSubview(blurView)
//    }
//    
//    
//    private func removeBlur(view: UIView) {
//        DispatchQueue.main.async {
//            view.subviews
//                .filter { $0 is UIVisualEffectView }
//                .forEach { $0.removeFromSuperview() }
//        }
//    }
//    
//    private func switchCallType(needChannelUpdate:Bool) {
//        DispatchQueue.main.async {
//            
//            if let dataModel = self.dataModel {
//                if dataModel.callType == 1 {
//                    // self.showOnlyAudioView()
//                    self.btnSpeaker.isHidden = false
//                    self.localContainer.isHidden = true
//                    self.remoteContainer.isHidden = false
//                    self.addBlur(view: self.remoteContainer)
//                    self.btnCamera.isHidden = true
//                    self.btnVideoPause.isHidden = false
//                    self.btnVideoPause.isSelected = true
//                  //  self.showMenuButtons()
//                    self.showSpeakerOptions()
//                    self.rtcService = CustomViewCallService(localView: self.localContainer, remoteView: self.remoteContainer, channelId: channelId, token: agoraToken, dataModel: dataModel, needChannelUpdate: needChannelUpdate)
//                    self.rtcService.rtcEngineDelegate = self
//                    self.rtcService.rtcEngine?.enableLocalVideo(false)
//                    self.startBackgroundTask()
//                    self.switchCallBtn.setImage(UIImage(named: "video.bubble@8x"), for: .normal)
//                } else {
//                    //self.hideOnlyAudioView()
//                    self.localContainer.isHidden = false
//                    self.remoteContainer.isHidden = false
//                    self.removeBlur(view: self.remoteContainer)
//                    self.btnSpeaker.isHidden = false
//                    self.btnCamera.isHidden = false
//                    self.btnVideoPause.isHidden = false
//                    self.btnVideoPause.isSelected = false
//                 //   self.showMenuButtons()
//                    self.showSpeakerOptions()
//                    self.rtcService = CustomViewCallService(localView: self.localContainer, remoteView: self.remoteContainer, channelId: channelId, token: agoraToken, dataModel: dataModel, needChannelUpdate: needChannelUpdate)
//                    self.rtcService.rtcEngineDelegate = self
//                    self.rtcService.rtcEngine?.enableLocalVideo(true)
//                    self.switchCallBtn.setImage(UIImage(named: "phone.bubble@8x"), for: .normal)
//                    self.startBackgroundTask()
//                }
//            }
//        }
//    }
//    
//    
//    
//    private func showMenuButtons() {
//        let title = dataModel?.callType == 1 ? NSLocalizedString("Switch to Video call", comment: "") : NSLocalizedString("Switch to Audio call", comment: "")
//        
//        var menuItems: [UIAction] {
//            return [
//                UIAction(title: title, image: nil, handler: { [weak self] (_) in
//                    guard let self = self else { return }
//                    if self.isStartCalling == true {
//                        if Reachability.isConnectedToNetwork() {
//                            let callType = self.dataModel?.callType == 1 ? 2 : 1
//                            DispatchQueue.main.async {
//                                MBProgressHUD.showAdded(to: self.view, animated: true)
//                            }
//                            self.sendCallSwitch(status: callType)
//                        } else {
//                            CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
//                        }
//                        
//                    }
//                })
//            ]
//        }
//        
//        let menu = UIMenu(title: "", image: nil, identifier: nil, options: [], children: menuItems)
//        switchCallBtn.menu = menu
//        switchCallBtn.showsMenuAsPrimaryAction = true
//    }
//    
//    func checkAudioRoutes() {
//        let currentRoute = AVAudioSession.sharedInstance().currentRoute
//        for output in currentRoute.outputs {
//            switch output.portType {
//            case .bluetoothA2DP, .bluetoothHFP, .bluetoothLE:
//                self.btnSpeaker.setBackgroundImage(UIImage(named: "bluetooth-66"), for: .normal)
//            case .builtInSpeaker:
//                self.btnSpeaker.setBackgroundImage(UIImage(named: "SpeakerOn"), for: .normal)
//            case .builtInReceiver, .headphones:
//                self.btnSpeaker.setBackgroundImage(UIImage(named: "SpeakerOff"), for: .normal)
//            default:
//                self.btnSpeaker.setBackgroundImage(UIImage(named: "SpeakerOn"), for: .normal)
//            }
//        }
//    }
//    
//    
//    private func showSpeakerOptions() {
//        let callType = dataModel?.callType ?? 1
//        let audioSession = AVAudioSession.sharedInstance()
//        var menuChildren = [UIAction]()
//        
//        // Always check for available Bluetooth routes
//        let availableInputs = audioSession.availableInputs ?? []
//        let currentRoute = audioSession.currentRoute
//        
//        // Add Bluetooth options if available
//        for input in availableInputs {
//            if input.portType == .bluetoothA2DP || input.portType == .bluetoothHFP || input.portType == .bluetoothLE {
//                let bluetooth = UIAction(title: input.portName,
//                                         image: UIImage(named: "bluetooth-2")) { [weak self] _ in
//                    guard let self = self else { return }
//                    try? audioSession.setPreferredInput(input)
//                    self.rtcService.rtcEngine?.setEnableSpeakerphone(false)
//                }
//                menuChildren.append(bluetooth)
//            }
//        }
//        
//        // Check current outputs for any connected Bluetooth devices
//        for output in currentRoute.outputs where (output.portType == .bluetoothA2DP || output.portType == .bluetoothHFP || output.portType == .bluetoothLE) {
//            // Only add if not already in menu
//            if !menuChildren.contains(where: { $0.title == output.portName }) {
//                let bluetooth = UIAction(title: output.portName,
//                                         image: UIImage(named: "bluetooth-2")) { [weak self] _ in
//                    guard let self = self else { return }
//                    // No need to change anything if already connected
//                    try? audioSession.setPreferredInput(output)
//                    self.rtcService.rtcEngine?.setEnableSpeakerphone(false)
//                }
//                menuChildren.append(bluetooth)
//            }
//        }
//        
//        
//        // Speaker option for video / audio  calls
//        let speaker = UIAction(title: "Speaker",
//                               image: UIImage(systemName: "speaker.wave.2.fill")) { [weak self] _ in
//            guard let self = self else { return }
//            try? audioSession.overrideOutputAudioPort(.speaker)
//            self.rtcService.rtcEngine?.setEnableSpeakerphone(true)
//           
//        }
//        menuChildren.append(speaker)
//        
//        
//        if callType == 1 {
//            let hasBluetoothConnected = AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: {
//                [.bluetoothA2DP, .bluetoothHFP, .bluetoothLE].contains($0.portType)
//            })
//            // iPhone receiver (earpiece) for audio calls
//            let receiver = UIAction(title: "iPhone",
//                                    image: UIImage(systemName: "iphone"),attributes: hasBluetoothConnected ? [.disabled] : []) { [weak self] _ in
//                guard let self = self else { return }
//                try? audioSession.overrideOutputAudioPort(.none)
//                self.rtcService.rtcEngine?.setEnableSpeakerphone(false)
//            }
//            menuChildren.append(receiver)
//        }
//        
//        let menu = UIMenu(title: "", children: menuChildren)
//        btnSpeaker.menu = menu
//        btnSpeaker.showsMenuAsPrimaryAction = true
//    }
//    
//    
//    @objc func audioRouteChanged(_ notification: Notification) {
//        checkAudioRoutes()
//        showSpeakerOptions()
//    }
//    
//    
//}
//
//extension VideoCallVC: AgoraRtcEngineDelegate {
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didOfflineOfUid uid: UInt, reason: AgoraUserOfflineReason) {
////        switch reason {
////        case .dropped : //Remote user offline due to network
////        case .quit : //Remote user offline due to leave channel
////        case .becomeAudience : //Remote user become Audience
////        @unknown default:  break
////        }
//    }
//    
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didVideoMuted muted: Bool, byUid uid: UInt) {
//        if uid == 0 || uid == Store.userDetails?.id ?? 0 {
//            print("didVideoMuted by login user")
//            print("didVideoMuted",muted)
//        } else {
//            print("didVideoMuted by remote user")
//            print("didVideoMuted",muted)
//        }
//        
//    }
//    
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, remoteVideoStateChangedOfUid uid: UInt, state: AgoraVideoRemoteState, reason: AgoraVideoRemoteReason, elapsed: Int) {
//        print("remoteVideoStateChangedOfUid with reason---",reason.rawValue)
//       // if dataModel?.callType == 2 {
//            switch reason.rawValue {
//            case 5 : showOnlyAudioView()
//            case 6 : hideOnlyAudioView()
//            default: hideOnlyAudioView()
//            }
//      //  } else {
//       //     showOnlyAudioView()
//       // }
//    }
//    
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinedOfUid uid: UInt, elapsed: Int) {
//        if self.bombSoundEffect?.isPlaying == true {
//            self.bombSoundEffect?.stop()
//        }
//        btnVideoPause.isUserInteractionEnabled = true
//        isStartCalling = true
//        if self.isCallSwitched == true {
//            if dataModel?.callType == 1 {
//                showOnlyAudioView()
//            } else {
//                hideOnlyAudioView()
//            }
//        } else {
//            if dataModel?.callType == 1 {
//                stopRippleEffectForAudioCall()
//            } else {
//                stopRippleEffect()
//            }
//        }
//    }
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, reportRtcStats stats: AgoraChannelStats) {
//        let (hours, minutes, seconds) = convertSecondsToHMS(Int(stats.duration))
//        let formattedTime = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
//        self.callDurationTime = formattedTime
//        
//        if stats.userCount == 2 {
//            callStatusWorkItem?.cancel()
//            callStatusWorkItem = nil
//            return
//        }
//    
//        if stats.userCount == 1 && self.isStartCalling == true && callStatusWorkItem == nil {
//            print("Scheduling callStatus in 8 seconds")
//            
//            callStatusWorkItem = DispatchWorkItem { [weak self] in
//                guard let self = self else { return }
//                self.sendCallStatus(status: "3")
//            }
//            
//            DispatchQueue.main.asyncAfter(deadline: .now() + 8.0, execute: callStatusWorkItem!)
//        }
//    }
//    
//}
//
//
//extension VideoCallVC: AVPictureInPictureControllerDelegate {
//    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
//       
//        self.view.isHidden = true
//        mainContainer.removeFromSuperview()
//        guard let vc = pictureInPictureController.contentSource?.activeVideoCallContentViewController else { return }
//        vc.preferredContentSize = CGSize(width: 130, height: 160)
//        vc.view.addSubview(mainContainer)
//        DispatchQueue.main.async {
//            self.mainContainer.snp.remakeConstraints { make in
//                make.edges.equalTo(UIEdgeInsets.zero)
//            }
//            self.localContainer.snp.remakeConstraints { make in
//                make.top.trailing.equalTo(4)
//                make.height.equalTo(80)
//                make.width.equalTo(50)
//            }
//            
//        }
//        
//    }
//    
//    
//    
//    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
//        self.view.isHidden = false
//        mainContainer.removeFromSuperview()
//        view.addSubview(mainContainer)
//        view.bringSubviewToFront(pipBtn)
//        view.bringSubviewToFront(localContainer)
//        view.bringSubviewToFront(controlContainer)
//        view.bringSubviewToFront(switchCallBtn)
//        DispatchQueue.main.async {
//            self.mainContainer.snp.makeConstraints { make in
//                make.left.top.bottom.right.equalTo(0)
//            }
//            self.localContainer.snp.remakeConstraints { make in
//                make.height.equalTo(160)
//                make.top.equalTo(50)
//                make.trailing.equalTo(30)
//                make.width.equalTo(120)
//            }
//        }
//        
//    }
//}
//
//
//extension VideoCallVC: AgoraRtmDelegate {
//    
//    func rtmKit(_ kit: AgoraRtmKit, connectionStateChanged state: AgoraRtmConnectionState, reason: AgoraRtmConnectionChangeReason) {
//        print("Connection state changed to \(state.rawValue) for reason \(reason.rawValue)")
//    }
//    
//    func rtmKit(_ kit: AgoraRtmKit, messageReceived message: AgoraRtmMessage, fromPeer peerId: String) {
//        print("Received message from \(peerId): \(message.text)")
//        print("Received message to \(Store.userDetails?.id ?? 0)")
//        let user2Id = ((dataModel?.senderID ?? 0) == (Store.userDetails?.id ?? 0) ? (dataModel?.receiverID ?? 0) : (dataModel?.senderID ?? 0)).description
//        guard let data = message.text.data(using: .utf8),
//              let payload = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers) as? [String: Any], peerId == user2Id  else {
//            print("AgoraRtmMessage return------------------------------------")
//            return
//        }
//        
//        print("Received payload",payload)
//        if let status = payload["status"] as? String {
//            self.handleCallStatus(status: (status))
//        }
//       
//        if let status = payload["callType"] as? Int {
//            print("callType get",status)
//            self.handleCallSwitch(callType: (status))
//        }
//        
//    }
//    
//    
//}
//
//extension VideoCallVC : AgoraRtmCallDelegate {
//    
//    
//    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationReceivedByPeer localInvitation: AgoraRtmLocalInvitation) {
//        print("localInvitation Received By Peer \(localInvitation.content ?? "")")
//    }
//    
//    // Call Invitation Accepted by Remote User
//    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationAccepted localInvitation: AgoraRtmLocalInvitation, withResponse response: String?) {
//        print("Invitation accepted by \(localInvitation.calleeId) with \(localInvitation.content ?? "")")
//    }
//    
//    // Local Invitation Refused
//    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationRefused localInvitation: AgoraRtmLocalInvitation, withResponse response: String?) {
//        print("Invitation refused by \(localInvitation.calleeId)")
//        CommonUtilities.shared.showAlert(message: NSLocalizedString("User is busy on another call", comment: ""))
//        print("callStatus 3 called in hangup" )
//        handleCallStatus(status: "3")
//    }
//    
//    func rtmCallKit(_ callKit: AgoraRtmCallKit, localInvitationFailure localInvitation: AgoraRtmLocalInvitation, errorCode: AgoraRtmLocalInvitationErrorCode) {
//        print("localInvitation Failure \(localInvitation.description) with error \(errorCode.rawValue)")
//    }
//    
//}
