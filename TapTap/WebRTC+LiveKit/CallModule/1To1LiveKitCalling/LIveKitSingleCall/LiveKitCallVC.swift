//
//  LiveKitCallVC.swift
//  TapTap
//
//  Created by cqlm2 on 23/02/26.
//

import UIKit
import LiveKit
import AVKit
import SnapKit
import Combine

class LiveKitCallVC: UIViewController, ObservableObject {
    
    @IBOutlet weak var remoteUserCollVw: UICollectionView!
    @IBOutlet weak var micBtn: UIButton!
    @IBOutlet weak var speakerBtn: UIButton!
    @IBOutlet weak var videoBtn: UIButton!
    @IBOutlet weak var switchCameraBtn: UIButton!
    @IBOutlet weak var localPreviewContainer: UIView!
    @IBOutlet weak var localInfoVw: UIView!
    @IBOutlet weak var localImgVw: UIImageView!
    @IBOutlet weak var localNameLbl: UILabel!
    @IBOutlet weak var addParticipantsBtn: UIButton!
    @IBOutlet weak var audioWaveImg: UIImageView!
    @IBOutlet weak var waveformView: WaveformView!
    
    private var cellReference = NSHashTable<WebRtcGroupCallCVC>.weakObjects()
    private var reloadWorkItem: DispatchWorkItem?
    var cancellables = Set<AnyCancellable>()
    var callingVM = LiveKitViewModel()
    var mailBoxVM = EncrpMailBoxViewModel()
    var walletViewModel = WalletViewModel()
    var room: Room?
    @Published var remoteParticipants: [RemoteParticipant] = []
    @Published var participantIds: Set<Int> = []
    var bombSoundEffect: AVAudioPlayer?
    var liveKitURL = ""
    var liveKitToken = ""
    var callId = ""
    var initiater = false
    var callMode: LiveKitCallMode = .video
    var invitedUserIds: Set<Int> = []
    var audioRouteWorkItem: DispatchWorkItem?
    var otherUserId = 0
    var otherUserName = ""
    var otherUserImage = ""
    var callStartTime: Int64?
    var isCallConnected = false
    var isCallLogSent = false
    
    // PiP sometimes fails because we dismiss the call VC immediately after
    // triggering PiP. Delay dismissal until PiP confirms startup.
    // Used by PiP lifecycle handlers in `LiveKitCall+Helper.swift`.
    var shouldDismissForPiPStart = false
    var hasEndedSession = false
    
    private let localVideoView: VideoView = {
        let v = VideoView()
        v.layoutMode = .fill
        v.mirrorMode = .auto
        v.clipsToBounds = true
        v.layer.cornerRadius = 12
        return v
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        LiveKitPIPManager.shared.delegate = self
        LiveKitPIPManager.shared.callVC = self
        LiveKitPIPManager.shared.setup(sourceView: self.view, room: nil)
        LiveKitPIPManager.shared.callType = self.callMode
        setupObserver()
        
        AudioRouteManager.shared.configure(for: callMode)
        
        setUpUI()
        bindViewModel()
        applyCallModeUI()
        
        if initiater {
            self.invitedUserIds = participantIds
            self.connectLiveKit()
            self.playRingTone()
        } else {
            self.acceptOneToOneCall(callId: self.callId)
        }
       
        if !SocketIOManager.sharedInstance.isConnected() {
            SocketIOManager.sharedInstance.connectMySocket()
        }
        self.activateListener()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        bombSoundEffect?.stop()
    }
    
    @IBAction func btnAddParticipant(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: String(describing: CallAddParticipantsVC.self)) as? CallAddParticipantsVC else {
            return
        }
        vc.callingVC = self
        vc.modalPresentationStyle = .pageSheet
        
        vc.callBack = { [weak self] invitedIds in
            guard let self = self else { return }
            self.invitedUserIds.formUnion(invitedIds)
        }
        
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        self.present(vc, animated: true)
    }
    
    
    @IBAction func btnSwitchCamera(_ sender: UIButton) {
        Task {
            guard let localVideoTrack = room?.localParticipant.localVideoTracks.first?.track as? LocalVideoTrack else { return }
            guard let cameraCapturer = localVideoTrack.capturer as? CameraCapturer else { return }
            try await cameraCapturer.switchCameraPosition()
        }
    }
    
    @IBAction func btnMinimizeWindow(_ sender: UIButton) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
            LiveKitPIPManager.shared.callVC = self
            shouldDismissForPiPStart = true
            LiveKitPIPManager.shared.start()
            // Dismiss in `willStartPictureInPicture()` once PiP is ready.
        }
    }
    
    @IBAction func btnEnableVideo(_ sender: UIButton) {
        if remoteParticipants.isEmpty {
            return
        }
        
        Task {
            let enabled = room?.localParticipant.isCameraEnabled() ?? false
            try await room?.localParticipant.setCamera(enabled: !enabled)
            sender.isSelected = enabled
            
            sender.isSelected = !enabled
            switchCameraBtn.isHidden = enabled
            
            let cameraTrack = room?.localParticipant.videoTracks
                .first(where: { $0.source == .camera })?
                .track as? LocalVideoTrack
            
            if !enabled {
                setupLocalPreview()
                localInfoVw.isHidden = true
                localVideoView.track = cameraTrack
            } else {
                localInfoVw.isHidden = false
                localVideoView.track = nil
            }
            
            //self.localInfoVw.isHidden = !enabled
            //self.localVideoView.track = enabled ? nil : cameraTrack
        }
    }
    
    @IBAction func btnMicAction(_ sender: UIButton) {
        Task {
            let enabled = room?.localParticipant.isMicrophoneEnabled() ?? false
            try await room?.localParticipant.setMicrophone(enabled: !enabled)
            sender.isSelected = enabled
        }
    }
    
    @IBAction func btnHangUp(_ sender: UIButton) {
        endLiveKitSession(sendLeaveSignal: true, dismissUI: true)
    }
  
}


extension LiveKitCallVC {
    
    @MainActor
    private func setUpUI() {
        
        self.localNameLbl.text = Store.userDetails?.username ?? ""
        self.localImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
        self.waveformView.barCount = 12
        self.waveformView.barColor = AppColors.whiteColor.value
        
        UIApplication.shared.isIdleTimerDisabled = true
        let xib = UINib(nibName: "WebRtcGroupCallCVC", bundle: nil)
        self.remoteUserCollVw.register(xib, forCellWithReuseIdentifier: "WebRtcGroupCallCVC")
        self.speakerBtn.showsMenuAsPrimaryAction = true
        self.showSpeakerOptions()
        self.updateLayoutForParticipants()
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleDrag(_:)))
        localPreviewContainer.addGestureRecognizer(panGesture)
        
     
        
        
    }
    
    private func setupObserver() {
        NotificationCenter.default.addObserver(self,selector: #selector(audioRouteChanged(_:)),name: AVAudioSession.routeChangeNotification,object: nil)
        
       // NotificationCenter.default.addObserver(self, selector: #selector(handleHomePressEvent), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(applicationTerminate), name: Notification.Name("applicationTerminate"), object: nil)
        
        NotificationCenter.default.addObserver(self,  selector: #selector(handleAppForeground), name: UIApplication.willEnterForegroundNotification, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(handleAppDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
    }
    
    
    @MainActor
    func connectLiveKit() {
        print("LiveKit URL:", liveKitURL)
        print("LiveKit Token:", liveKitToken)
        
        self.room = Room(delegate: self)
        
        let roomOptions = RoomOptions(adaptiveStream: true, suspendLocalVideoTracksInBackground: false)
        //dynacast: callMode == .video,
        Task {
            do {
                try await room?.connect(url: liveKitURL, token: liveKitToken, roomOptions: roomOptions)
                try await room?.localParticipant.setMicrophone(enabled: true)
                AudioRouteManager.shared.configure(for: callMode)
                
                room?.localParticipant.add(delegate: self)
                LiveKitCallManager.shared.startLiveKitCall(callId: self.callId)
                LiveKitPIPManager.shared.updateRoom(self.room!)
                
                if callMode == .video {
                    try await room?.localParticipant.setCamera(enabled: true)
                    self.setupLocalPreview()
                    
                    let localTrack = room?.localParticipant.videoTracks
                        .first(where: { $0.source == .camera })?
                        .track as? LocalVideoTrack
                    LiveKitPIPManager.shared.setLocalVideoTrack(localTrack)
                } else {
                    // audio call → camera OFF by default
                    try await room?.localParticipant.setCamera(enabled: false)
                    LiveKitPIPManager.shared.setLocalVideoTrack(nil)
                }
                
                
                await setParticipants()
                checkAudioRoutes()
                print("connected to server version: \(String(describing: room?.serverVersion))")
            } catch {
                print("LiveKit connect failed")
                print("Error:", error)
                self.endLiveKitSession(sendLeaveSignal: false, dismissUI: true)
            }
            
        }
    }
    
    @MainActor
    private func applyCallModeUI() {
        
        switch callMode {
            
        case .video:
            videoBtn.isHidden = false
            switchCameraBtn.isHidden = false
            localPreviewContainer.isHidden = false
            remoteUserCollVw.isHidden = false
            localInfoVw.isHidden = true
            
        case .audio:
//            videoBtn.isHidden = true
//            switchCameraBtn.isHidden = true
//            localPreviewContainer.isHidden = false
//            localInfoVw.isHidden = false
            
            
            videoBtn.isHidden = false        // allow enabling video
                switchCameraBtn.isHidden = true  // camera switch hidden until enabled
                localPreviewContainer.isHidden = false
                localInfoVw.isHidden = false
                videoBtn.isSelected = false      // default camera OFF
            
            
        }
    }
    
    @MainActor
    func setupLocalPreview() {
        localPreviewContainer.addSubview(localVideoView)
        localPreviewContainer.bringSubviewToFront(self.switchCameraBtn)
        localVideoView.frame = localPreviewContainer.bounds
        localVideoView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        let cameraTrack = room?.localParticipant.videoTracks
            .first(where: { $0.source == .camera })?
            .track as? LocalVideoTrack
        
        
        if let cameraCapturer = cameraTrack?.capturer as? CameraCapturer {
            if cameraCapturer.isMultitaskingAccessSupported {
                cameraCapturer.isMultitaskingAccessEnabled = true
            }
        }
        localVideoView.track = cameraTrack
    }
    
    @MainActor
    func setParticipants() async {
        guard let room = self.room else { return }
        remoteParticipants = Array(room.remoteParticipants.values)
            .sorted { ($0.sid?.description ?? "") < ($1.sid?.description ?? "") }
        remoteUserCollVw.reloadData()
        updateLayoutForParticipants()
    }
    
    
    @MainActor
    private func addParticipant(_ participant: RemoteParticipant) {
        
        if let idStr = participant.identity?.stringValue,
           let id = Int(idStr) {
            invitedUserIds.remove(id)
        }
        
        guard !remoteParticipants.contains(where: { $0.identity == participant.identity }) else { return }
        remoteParticipants.append(participant)
        
        if let idStr = participant.identity?.stringValue,
              let id = Int(idStr) {
               participantIds.insert(id)
           }
        
        remoteParticipants.sort { ($0.sid?.description ?? "") < ($1.sid?.description ?? "") }
        reloadParticipantsSafely()
    }
    
    @MainActor
    private func removeParticipant(_ participant: RemoteParticipant) {
        
        if let idStr = participant.identity?.stringValue,
           let id = Int(idStr) {
            participantIds.remove(id)
        }
        
        remoteParticipants.removeAll { $0.identity == participant.identity }
        reloadParticipantsSafely()
        
        if remoteParticipants.isEmpty {
            self.handleCallLog()
            self.endLiveKitSession(sendLeaveSignal: true, dismissUI: true)
        }
        
    }
    
    @MainActor
    private func reloadParticipantsSafely() {
        reloadWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.remoteUserCollVw.reloadData()
            self?.updateLayoutForParticipants()
            self?.remoteUserCollVw.performBatchUpdates(nil) { _ in
                self?.reComputeVideoViewEnabled()
            }
            
        }
        reloadWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: workItem)
    }
    
    
}

extension LiveKitCallVC: RoomDelegate, ParticipantDelegate {
    
    func room(_: Room, didUpdateConnectionState connectionState: ConnectionState, from _: ConnectionState) {
    
        Task { @MainActor in
            if case .disconnected = connectionState {
                remoteParticipants = []
                remoteUserCollVw.reloadData()
                self.endLiveKitSession(sendLeaveSignal: false, dismissUI: true)
            }
        }
    }
    
    func room(_: Room, participantDidConnect participant: RemoteParticipant) {
        Task { @MainActor in
            bombSoundEffect?.stop()
            addParticipant(participant)
            
            if String(self.otherUserId) == participant.identity?.stringValue {
                if !self.isCallConnected {
                    isCallConnected = true
                    self.callStartTime = Int64(Date().timeIntervalSince1970 * 1000)
                }
            }
        }
    }
    
    func room(_: Room, participantDidDisconnect participant: RemoteParticipant) {
        Task { @MainActor in
            bombSoundEffect?.stop()
            removeParticipant(participant)

        }
    }
    
    func room(_ room: Room, didDisconnectWithError error: LiveKitError?) {
        print("Room didDisconnectWithError----", error as Any)
        DispatchQueue.main.async {
            LiveKitCallManager.shared.endLiveKitCall()
            self.handleCallLog()
            self.endLiveKitSession(sendLeaveSignal: false, dismissUI: true)
        }
    }
    
    func room(_ room: Room, didFailToConnectWithError error: LiveKitError?) {
        print("Room didFailToConnectWithError----", error as Any)
        DispatchQueue.main.async {
            self.endLiveKitSession(sendLeaveSignal: false, dismissUI: true)
        }
    }
    
    func participant(_ participant: Participant, didUpdateIsSpeaking isSpeaking: Bool) {
        guard participant.identity == self.room?.localParticipant.identity else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            print("local participant isSpeaking----",isSpeaking)
            print("local participant audioLevel----",participant.audioLevel)
            
            if isSpeaking {
                waveformView.update(audioLevel: participant.audioLevel)
                //self.startWaveAnimation(view: self.audioWaveImg)
            } else {
                waveformView.update(audioLevel: 0)
               // self.stopWaveAnimation(view: self.audioWaveImg)
            }
        }
        
    }

    
}


extension LiveKitCallVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        reComputeVideoViewEnabled()
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return remoteParticipants.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = remoteUserCollVw.dequeueReusableCell(withReuseIdentifier: "WebRtcGroupCallCVC", for: indexPath) as? WebRtcGroupCallCVC else { return UICollectionViewCell() }
        
        cellReference.add(cell)
        cell.participant = remoteParticipants[indexPath.row]
      //  if callMode == .audio {
       //     cell.disableVideoRendering()
       // }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return .zero
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return .zero
    }
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return .zero
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let count = remoteParticipants.count
        let width = collectionView.bounds.width
        let height = collectionView.bounds.height
        
        // Special cases
        if count == 1 {
            return CGSize(width: width, height: height)
        }
        
        if count == 2 {
            return CGSize(width: width, height: height / 2)
        }
        
        // Rows calculation (ceil for odd counts)
        let rows = CGFloat((count + 1) / 2)
        let cellHeight = height / rows
        
        // If odd & last item → full width
        if count % 2 == 1 && indexPath.item == count - 1 {
            return CGSize(width: width, height: cellHeight)
        }
        
        // Default: 2 columns
        return CGSize(width: width / 2, height: cellHeight)
    }
    
    
    
    func reComputeVideoViewEnabled() {
        let visibleCells = remoteUserCollVw.visibleCells.compactMap { $0 as? WebRtcGroupCallCVC }
        let offScreenCells = cellReference.allObjects.filter { !visibleCells.contains($0) }
        
        for cell in visibleCells.filter({ !$0.videoView.isEnabled }) {
            print("setting cell#\(cell.userNameLbl.text ?? "") to true")
            cell.videoView.isEnabled = true
        }
        
        for cell in offScreenCells.filter(\.videoView.isEnabled) {
            print("setting cell#\(cell.userNameLbl.text ?? "") to false")
            cell.videoView.isEnabled = false
        }
    }
    
    
}

extension LiveKitCallVC: LiveKitPIPManagerDelegate {
    
    func willStartPictureInPicture() {
        guard shouldDismissForPiPStart else { return }
        shouldDismissForPiPStart = false
        DispatchQueue.main.async { [weak self] in
            self?.dismiss(animated: false)
        }
    }
    
    func willStopPictureInPicture() {
        print("willStopPictureInPicture")
        
        if let meetingVC = LiveKitPIPManager.shared.callVC {
            if currentViewController() != meetingVC {
                DispatchQueue.main.async {
                    currentViewController()?.present(meetingVC, animated: false)
                }
            }
            LiveKitPIPManager.shared.callVC = nil
        }
        
        if self.room == nil {
            LiveKitCallManager.shared.endLiveKitCall()
        }
        
    }
    
}


extension LiveKitCallVC {
    
    private func getUserLeft(_ participant: Participant?) {
        
        guard
            let metadata = participant?.metadata,
            let data = metadata.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let userName = json["name"] as? String
        else { return }
        CommonUtilities.shared.showToast(message: "\(userName) left", color: AppColors.yellowNew.value, textColor: .black)
    }
    
    
    private func activateListener() {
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
        
        SocketIOManager.sharedInstance.participantUpdateListener { result in
            switch result {

            case .success(let json):
               
                if json.callId == self.callId {

                    let joined = json.allJoinedUsers ?? []
                    let invited = json.newParticipants ?? []

                    DispatchQueue.main.async {
                        self.participantIds = Set((joined + invited).compactMap { Int($0) })
                    }
                }

            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    
    private func handleCallStatus(_ status: String) {
        
        switch status {
        case "busy":
            
            let busyMsg = NSLocalizedString("User is busy on another call", comment: "")
            let callRejectMsg = NSLocalizedString("Call reject", comment: "")
            let alertMsg = status == "busy" ? busyMsg : callRejectMsg
            CommonUtilities.shared.showAlert(message: alertMsg)
            
        case "reject":
            if remoteParticipants.isEmpty {
                self.endLiveKitSession(sendLeaveSignal: true, dismissUI: true)
            }
            
        default:
            break
        }
    }
    
}
extension LiveKitCallVC {
    
    
    func getRoomId(userA: String, userB: String) -> String {
        let sorted = [userA, userB].sorted()
        return "chat_\(sorted[0])_\(sorted[1])"
    }
    
    func saveTextMessage(receiverId: String, userName: String,userImage: String, roomId: String, msgId: String, text: String, timestamp: Int64, isSentByMe: Bool,replyToId: String, lastMessage: String) {
       
        // Save in background context
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgId, toUserID: receiverId, senderId: String(Store.userDetails?.id ?? 0), receiverId: receiverId, userName: userName, userImage: userImage, roomID: roomId, text: text, isSentByMe: isSentByMe, msgType: ChatMessageType.callLogs.rawValue, timestamp: timestamp, replyToId: replyToId, lastMessage: lastMessage) { message in  }
        }
    
    
    func sendCallLog() {
        
        let toUserId = String(self.otherUserId)
        
        let isCaller = self.initiater
        let callType = self.callMode.rawValue
        
        let endTime = Int64(Date().timeIntervalSince1970 * 1000)
        
        let durationSeconds: Int
        if isCallConnected {
            let callStartTime = callStartTime ?? 0
            durationSeconds = Int((endTime - callStartTime) / 1000)
        } else {
            durationSeconds = 0
        }
        
        let status = isCallConnected ? "completed" : "missed"
        let direction = isCaller ? "outgoing" : "incoming"
        //let direction = "outgoing"
        
        // CALL JSON
        let json: [String: Any] = [
            "type": "call",
            "call_type": callType,
            "direction": direction,
            "status": status,
            "duration": durationSeconds
        ]
        
        let msgId = UUID().uuidString
        let currentTime = Int64(Date().timeIntervalSince1970)
        let myUserId = String(Store.userDetails?.id ?? 0)
        
        let roomId = getRoomId(userA: myUserId, userB: toUserId)
        
        
        let messageString: String
        if let data = try? JSONSerialization.data(withJSONObject: json),
           let str = String(data: data, encoding: .utf8) {
            messageString = str
        } else {
            messageString = ""
        }
        
        let msg = ChatMessageModel(id: msgId, roomId: roomId, senderId: myUserId, receiverId: toUserId, messageType: ChatMessageType.callLogs.rawValue, message: messageString, timestamp: currentTime,extensionStr: "",isForward: 0, deliveryStatus: 0, isFromCurrentUser: true, replyToId: "")
        
        
        // SAVE LOCAL (CoreData / DB)
        DispatchQueue.global(qos: .background).async { [self] in
            let icon = (callType == "video") ? "🎥" : "📞"
            let lastMsg = (status == "missed") ? "\(icon) Missed \(callType) call" : "\(icon) \(callType.capitalized) call"
            
            self.saveTextMessage(receiverId: msg.receiverId, userName: self.otherUserName, userImage: self.otherUserImage, roomId: msg.roomId, msgId: msg.id, text: msg.message, timestamp: msg.timestamp, isSentByMe: true, replyToId: msg.replyToId, lastMessage: lastMsg)
            
            
        }
        
        // MAILBOX
        do {
            
            let innerJson: [String: Any] = [
                "id": msg.id,
                "roomId": msg.roomId,
                "senderId": msg.senderId,
                "receiverId": msg.receiverId,
                "messageType": msg.messageType,
                "message": msg.message,
                "timestamp": msg.timestamp
            ]
            
            let innerData = try JSONSerialization.data(withJSONObject: innerJson)
            
            WebRtcShareExtManager.shared.initWebRtc(roomID: roomId)
            let encryptedData = try WebRtcShareExtManager.shared.encryptMessage(innerData)
            let base64Cipher = encryptedData.base64EncodedString()
            let recipientPkString = WebRtcShareExtManager.shared.deriveRecipientPkBase64(userId: (toUserId), roomId: roomId)
             
            // API CALL
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString, topic: "single_chat", ciphertextBlob: base64Cipher, messageType: msg.messageType, sendPush: false)
           
            if status == "missed"  {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.walletViewModel.sendPushToReceiver(userId: msg.receiverId, message: "Missed \(callType) call from \(Store.userDetails?.name ?? "")", type: "2", showLoader: false)
                }
            }
            
        } catch {
            print("Mailbox failed: \(error.localizedDescription)")
        }
        
    }
    
     func handleCallLog() {
        
        // Only initiator should log
        guard initiater else { return }
        
        // Prevent duplicate logs
        guard !isCallLogSent else { return }
        isCallLogSent = true
        
        print("handleCallLog called | connected: \(isCallConnected)")
        
        self.sendCallLog()
    }
    
}

