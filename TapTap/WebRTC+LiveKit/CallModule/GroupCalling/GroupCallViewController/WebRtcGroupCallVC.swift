//
//  WebRtcGroupCallVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/12/25.
//

import UIKit
import LiveKit
import AVKit
import SnapKit


class WebRtcGroupCallVC: UIViewController {
    
    @IBOutlet weak var remoteUserCollVw: UICollectionView!
    @IBOutlet weak var pipBtn: UIButton!
    @IBOutlet weak var micBtn: UIButton!
    @IBOutlet weak var speakerBtn: UIButton!
    @IBOutlet weak var videoBtn: UIButton!
    @IBOutlet weak var switchCameraBtn: UIButton!
    @IBOutlet weak var controlContainer: UIView!
    @IBOutlet weak var localPreviewContainer: UIView!
    @IBOutlet weak var localInfoVw: UIView!
    @IBOutlet weak var localImgVw: UIImageView!
    @IBOutlet weak var localNameLbl: UILabel!
    @IBOutlet weak var groupInfoVw: UIView!
    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var waveformView: WaveformView!
    
    private var cellReference = NSHashTable<WebRtcGroupCallCVC>.weakObjects()
    private var reloadWorkItem: DispatchWorkItem?
    private var timer: Timer?
    private var localCameraTrack: LocalVideoTrack?
    
    var room: Room?
    var remoteParticipants = [RemoteParticipant]()
    var groupCallVM = GroupCallViewModel()
    let ringtone = "dialar.mp3"
    var bombSoundEffect: AVAudioPlayer?
    var liveKitURL = ""
    var liveKitToken = ""
    var groupName = ""
    var groupImgUrl = ""
    var callId = ""
    var initiater = false
    var callMode: LiveKitCallMode = .video
    var audioRouteWorkItem: DispatchWorkItem?
    private let localVideoView: VideoView = {
        let v = VideoView()
        v.layoutMode = .fill
        v.mirrorMode = .auto
        v.clipsToBounds = true
        v.layer.cornerRadius = 12
        return v
    }()

    // When starting PiP we sometimes dismiss the call VC immediately after
    // triggering PiP. Delay dismissal until PiP confirms startup.
    var shouldDismissForPiPStart = false
    var hasEndedSession = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        GroupPIPManager.shared.delegate = self
        GroupPIPManager.shared.groupVC = self
        GroupPIPManager.shared.setup(sourceView: self.view, room: nil)
        GroupPIPManager.shared.callType = self.callMode == .video ? .video : .audio
        setupObserver()
        
        AudioRouteManager.shared.configure(for: callMode)
        
        setUpUI()
        applyCallModeUI()
        connectLiveKit()
        UIApplication.shared.isIdleTimerDisabled = true
        if initiater {
            self.playRingTone()
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        timer?.invalidate()
        timer = nil
        bombSoundEffect?.stop()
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
            GroupPIPManager.shared.groupVC = self
            shouldDismissForPiPStart = true
            GroupPIPManager.shared.start()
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
            
           // self.localInfoVw.isHidden = !enabled
            //self.localVideoView.track = enabled ? nil : cameraTrack
            
            if !enabled {
                setupLocalPreview()
                localInfoVw.isHidden = true
                localVideoView.track = cameraTrack
            } else {
                localInfoVw.isHidden = false
                localVideoView.track = nil
            }
            
        }
    }
    
    @IBAction func btnMicAction(_ sender: UIButton) {
        Task {
            let enabled = room?.localParticipant.isMicrophoneEnabled() ?? false
            try await room?.localParticipant.setMicrophone(enabled: !enabled)
            sender.isSelected = enabled
        }
    }
    
    @MainActor
    @IBAction func btnHangUp(_ sender: UIButton) {
        endGroupSession(sendLeaveSignal: true, dismissUI: true, reason: "reject")
    }
    
}

extension WebRtcGroupCallVC {
    
    @MainActor
    private func setUpUI() {
        self.localNameLbl.text = Store.userDetails?.username ?? ""
        self.localImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
        self.groupImgVw.imageLoadGroup(imageUrl: self.groupImgUrl)
        self.groupNameLbl.text = self.groupName
        self.waveformView.barCount = 12
        self.waveformView.barColor = AppColors.whiteColor.value
        
        let xib = UINib(nibName: "WebRtcGroupCallCVC", bundle: nil)
        self.remoteUserCollVw.register(xib, forCellWithReuseIdentifier: "WebRtcGroupCallCVC")
        self.speakerBtn.showsMenuAsPrimaryAction = true
        self.showSpeakerOptions()
        self.updateLayoutForParticipants()
        UIApplication.shared.isIdleTimerDisabled = false
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleDrag(_:)))
        localPreviewContainer.addGestureRecognizer(panGesture)
        
       
        
      //  timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true, block: { [weak self] _ in
       //     guard let self else { return }
       //     reComputeVideoViewEnabled()
       // })
        
        
    }
    
    
    func setupObserver() {
        NotificationCenter.default.addObserver(self,selector: #selector(audioRouteChanged(_:)),name: AVAudioSession.routeChangeNotification,object: nil)
        
       // NotificationCenter.default.addObserver(self, selector: #selector(handleHomePressEvent), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(applicationTerminate), name: Notification.Name("applicationTerminate"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleAppDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        NotificationCenter.default.addObserver(self,  selector: #selector(handleAppForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
    }
    
    @MainActor
    func connectLiveKit() {
        print("LiveKit URL:", liveKitURL)
        print("LiveKit Token:", liveKitToken)
        
        self.room = Room(delegate: self)

        let roomOptions = RoomOptions(adaptiveStream: true, suspendLocalVideoTracksInBackground: false)
        //dynacast: callMode == .video
        Task {
            do {
                try await room?.connect(url: liveKitURL, token: liveKitToken, roomOptions: roomOptions)
                try await room?.localParticipant.setMicrophone(enabled: true)
                AudioRouteManager.shared.configure(for: callMode)
                
                room?.localParticipant.add(delegate: self)
                GroupCallManager.shared.startGroupCall(callId: self.callId)
                GroupPIPManager.shared.updateRoom(room!)
                
//                if callMode == .video {
//                    try await room?.localParticipant.setCamera(enabled: true)
//                    self.setupLocalPreview()
//                }
            
                
                if callMode == .video {
                    try await room?.localParticipant.setCamera(enabled: true)
                    self.setupLocalPreview()
                    let localTrack = room?.localParticipant.videoTracks
                        .first(where: { $0.source == .camera })?
                        .track as? LocalVideoTrack
                    GroupPIPManager.shared.setLocalVideoTrack(localTrack)
                } else {
                    // audio call → camera OFF by default
                    try await room?.localParticipant.setCamera(enabled: false)
                    GroupPIPManager.shared.setLocalVideoTrack(nil)
                }
                
                
                
                await setParticipants()
                checkAudioRoutes()
                print("connected to server version: \(String(describing: room?.serverVersion))")
            } catch {
                print("LiveKit connect failed")
                print("Error:", error)
                self.endGroupSession(sendLeaveSignal: false, dismissUI: true, reason: "connect_failed")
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
//            localPreviewContainer.isHidden = true
//            localInfoVw.isHidden = true
            
            videoBtn.isHidden = false        // allow enabling video
                switchCameraBtn.isHidden = true  // camera switch hidden until enabled
                localPreviewContainer.isHidden = false
                localInfoVw.isHidden = false
                videoBtn.isSelected = false
            
        }
    }
            
    @MainActor
     func setupLocalPreview() {
        localPreviewContainer.addSubview(localVideoView)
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
        guard !remoteParticipants.contains(where: { $0.identity == participant.identity }) else { return }
        remoteParticipants.append(participant)
        remoteParticipants.sort { ($0.sid?.description ?? "") < ($1.sid?.description ?? "") }
        reloadParticipantsSafely()
    }

    @MainActor
    private func removeParticipant(_ participant: RemoteParticipant) {
        remoteParticipants.removeAll { $0.identity == participant.identity }
        reloadParticipantsSafely()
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

extension WebRtcGroupCallVC: RoomDelegate, ParticipantDelegate {
    
    func room(_: Room, didUpdateConnectionState connectionState: ConnectionState, from _: ConnectionState) {
        print("connection state did update")
        Task { @MainActor in
            if case .disconnected = connectionState {
                remoteParticipants = []
                remoteUserCollVw.reloadData()
                self.endGroupSession(sendLeaveSignal: false, dismissUI: true, reason: "disconnect")
            }
        }
    }
    
    func room(_: Room, participantDidConnect participant: RemoteParticipant) {
        Task { @MainActor in
            bombSoundEffect?.stop()
            addParticipant(participant)
        }
    }
    
    func room(_: Room, participantDidDisconnect participant: RemoteParticipant) {
        Task { @MainActor in
            bombSoundEffect?.stop()
            removeParticipant(participant)
        }
    }
    
    func room(_ room: Room, didDisconnectWithError error: LiveKitError?) {
        print("didDisconnectWithError---", error?.localizedDescription as Any)
        DispatchQueue.main.async {
            self.endGroupSession(sendLeaveSignal: false, dismissUI: true, reason: "disconnect")
        }
    }
    
    func room(_ room: Room, didFailToConnectWithError error: LiveKitError?) {
        if let error {
            print("didFailToConnectWithError---", error)
        }
        DispatchQueue.main.async {
            self.endGroupSession(sendLeaveSignal: false, dismissUI: true, reason: "disconnect")
        }
    }
    
    func participant(_ participant: Participant, didUpdateIsSpeaking isSpeaking: Bool) {
        guard participant.identity == self.room?.localParticipant.identity else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if isSpeaking {
                waveformView.update(audioLevel: participant.audioLevel)
            } else {
                waveformView.update(audioLevel: 0)
            }
        }
        
    }
    
}

extension WebRtcGroupCallVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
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
//        if callMode == .audio {
//            cell.disableVideoRendering()
//        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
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

extension WebRtcGroupCallVC: GroupPIPManagerDelegate {
    
    func willStartPictureInPicture() {
        guard shouldDismissForPiPStart else { return }
        shouldDismissForPiPStart = false
        DispatchQueue.main.async { [weak self] in
            self?.dismiss(animated: false)
        }
    }
    
    func willStopPictureInPicture() {
        print("willStopPictureInPicture")
        
        guard let meetingVC = GroupPIPManager.shared.groupVC else { return }
        DispatchQueue.main.async {
            if currentViewController() != meetingVC {
                currentViewController()?.present(meetingVC, animated: false)
            }
            GroupPIPManager.shared.groupVC = nil
        }
    }
    
}
