//
//  GroupPIPManager.swift
//  TapTap
//
//  Created by cqlm2 on 13/01/26.
//

import UIKit
import AVFoundation
import AVKit
import LiveKit
import CoreMedia
import CoreVideo


protocol GroupPIPManagerDelegate: AnyObject {
    func willStartPictureInPicture()
    func willStopPictureInPicture()
}


extension GroupPIPManagerDelegate {
    func willStartPictureInPicture() {}
    func willStopPictureInPicture() {}
}


final class GroupPIPManager: NSObject, RoomDelegate {

    func room(_ room: Room, didUpdateSpeakingParticipants speakers: [Participant]) {

        guard pipController?.isPictureInPictureActive == true else { return }
        Task { @MainActor in
            updateFromActiveSpeaker(room: room)
        }
        
    }
    
    func room(_ room: Room, participant: RemoteParticipant, didSubscribeTrack publication: RemoteTrackPublication) {
        guard pipController?.isPictureInPictureActive == true else { return }
        Task { @MainActor in
            if publication.kind == .video {
                updateFromActiveSpeaker(room: room)
            }
        }
    }
    

    
    static let shared = GroupPIPManager()
    weak var delegate: GroupPIPManagerDelegate?
    var groupVC: WebRtcGroupCallVC?
    private var pipController: AVPictureInPictureController?
    var callType: CallType = .video
    weak var room: Room?
    weak var localVideoTrack: LocalVideoTrack?
    private var pipContainerView: PiPContainerViewNew?
    private var currentSpeakerSid: Participant.Sid?
    
    var isActive: Bool {
        pipController?.isPictureInPictureActive ?? false
    }
    
    enum CallType {
        case audio
        case video
    }

    
    func setup(sourceView: UIView, room: Room?) {
        self.room = room
        
        if let room = room {
            room.add(delegate: self)
        }
        
        
        let callViewController = AVPictureInPictureVideoCallViewController()
        
        callViewController.preferredContentSize = CGSize(width: 130, height: 160)
        let pipContentSource = AVPictureInPictureController.ContentSource(activeVideoCallSourceView: sourceView, contentViewController: callViewController)
        
        let pipController = AVPictureInPictureController(contentSource: pipContentSource)
        
        pipController.canStartPictureInPictureAutomaticallyFromInline = true
        pipController.delegate = self
        self.pipController = pipController
    }
    
    func updateRoom(_ room: Room) {
        self.room = room
        room.add(delegate: self)
        
        // If PiP is already active, refresh its content now that the room is available.
        guard pipController?.isPictureInPictureActive == true else { return }
        Task { @MainActor in
            let remotes = room.remoteParticipants.values
            if remotes.isEmpty {
                handleNoParticipants()
            } else {
                updateFromActiveSpeaker(room: room)
            }
        }
    }

    func setLocalVideoTrack(_ track: LocalVideoTrack?) {
        self.localVideoTrack = track
        
        // If PiP is already active and we were previously showing a placeholder
        // (because camera/local track wasn't ready yet), refresh now.
        guard pipController?.isPictureInPictureActive == true else { return }
        Task { @MainActor in
            handleNoParticipants()
        }
    }
    
    func start() {
        pipController?.startPictureInPicture()
    }
    
    func stop() {
        pipController?.stopPictureInPicture()
    }
    
    func destroy() {
        stop()
        pipContainerView?.removeFromSuperview()
        pipContainerView = nil
        pipController = nil
        room = nil
    }
    
    private func updateActiveSpeaker(from speakers: [Participant]) {
        guard let container = pipContainerView else { return }
        
        guard let speaker = speakers.first else { return }
        guard speaker.sid != currentSpeakerSid else { return } // prevent re-attach loop
        
        guard
            let publication = speaker.videoTracks.first(where: { !$0.isMuted }),
            let track = publication.track as? VideoTrack
        else {
            Task { @MainActor in
                container.updateVideoTracks(remote: nil,placeHolderName: extractUserName(from: speaker.metadata) ?? appName)
            }
            return
        }
        
        currentSpeakerSid = speaker.sid
        
        Task { @MainActor in
            let name = extractUserName(from: speaker.metadata) ?? appName
            container.updateVideoTracks(remote: track, placeHolderName: name)
        }
        
    }
    
    private func extractUserName(from metadata: String?) -> String? {
        guard
            let metadata,
            let data = metadata.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let name = json["name"] as? String
        else {
            return nil
        }
        return name
    }
    
    
    private func selectActiveSpeakerTrack(from room: Room) -> (track: VideoTrack, metadata: String?)? {
        
        return room.remoteParticipants.values
            .sorted { $0.audioLevel > $1.audioLevel }
            .compactMap { participant -> (VideoTrack, String?)? in
                
                guard
                    let publication = participant.videoTracks.first(where: { !$0.isMuted }),
                    let track = publication.track as? VideoTrack
                else {
                    return nil
                }
                
                return (track, participant.metadata)
            }
            .first
    }
    
    @MainActor
    private func updatePiPView(videoTrack: VideoTrack?,participantName: String) {
        guard let container = pipContainerView else { return }

        switch callType {

        case .audio:
            // Always placeholder for audio call
            container.updateVideoTracks(remote: nil,
                                         placeHolderName: participantName)

        case .video:
            if let track = videoTrack, !track.isMuted {
                container.updateVideoTracks(remote: track,
                                             placeHolderName: participantName)
            } else {
                // Video paused / muted
                container.updateVideoTracks(remote: nil,
                                             placeHolderName: participantName)
            }
        }
    }

    
    @MainActor
    private func handleNoParticipants() {

        let name = extractUserName(from: room?.localParticipant.metadata) ?? appName

        switch callType {

        case .audio:
            updatePiPView(videoTrack: nil, participantName: name)

        case .video:
            updatePiPView(videoTrack: localVideoTrack,
                          participantName: name)
        }
    }

    @MainActor
    private func updateFromActiveSpeaker(room: Room) {

        guard let speaker = room.remoteParticipants.values
            .sorted(by: { $0.audioLevel > $1.audioLevel })
            .first
        else {
            handleNoParticipants()
            return
        }

        let name = extractUserName(from: speaker.metadata) ?? appName

        let videoTrack = speaker.videoTracks
            .first(where: { !$0.isMuted })?
            .track as? VideoTrack

        updatePiPView(videoTrack: videoTrack,
                      participantName: name)
    }

    
}

extension GroupPIPManager: AVPictureInPictureControllerDelegate {
    
    func pictureInPictureControllerWillStartPictureInPicture(_ controller: AVPictureInPictureController) {
        guard
            let vc = controller.contentSource?
                .activeVideoCallContentViewController
            
        else { return }
        
        let container = PiPContainerViewNew(frame: .zero)
        pipContainerView = container
        
        vc.view.addSubview(container)
        container.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: vc.view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: vc.view.trailingAnchor),
            container.topAnchor.constraint(equalTo: vc.view.topAnchor),
            container.bottomAnchor.constraint(equalTo: vc.view.bottomAnchor)
        ])
        
//        Task { @MainActor in
//            if let result = selectActiveSpeakerTrack(from: room) {
//                let name = extractUserName(from: result.metadata) ?? appName
//                container.updateVideoTracks(remote: result.track, placeHolderName: name)
//            }
//        }
        
        if let room = room {
            Task { @MainActor in
                let remotes = room.remoteParticipants.values
                
                if remotes.isEmpty {
                    handleNoParticipants()
                } else {
                    updateFromActiveSpeaker(room: room)
                }
            }
        } else {
            print("pictureInPictureControllerWillStartPictureInPicture room is nil")
            let name = appName
            Task { @MainActor in
                // Prefer local video if PiP starts before the room is attached.
                let track: VideoTrack? = (callType == .video) ? localVideoTrack : nil
                updatePiPView(videoTrack: track, participantName: name)
            }
            
        }

        
        delegate?.willStartPictureInPicture()
    }
    
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        delegate?.willStopPictureInPicture()
        debugPrint("pictureInPictureControllerWillStopPictureInPicture")
    }
    
    func pictureInPictureControllerDidStopPictureInPicture(_ controller: AVPictureInPictureController) {
        print("pictureInPictureControllerDidStopPictureInPicture")
        pipContainerView?.removeFromSuperview()
        pipContainerView = nil
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        completionHandler(true)
    }
    
    
    
    
}



final class PiPContainerViewNew: UIView {
    
    private let videoView = PiPVideoViewNew()
    var placeHolderVw: VideoPipView?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .black
        
        addSubview(videoView)
        videoView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            videoView.leadingAnchor.constraint(equalTo: leadingAnchor),
            videoView.trailingAnchor.constraint(equalTo: trailingAnchor),
            videoView.topAnchor.constraint(equalTo: topAnchor),
            videoView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        setupPlaceholder()
        
//        videoView.onVideoStateChanged = { [weak self] isVideoOn in
//            guard let self else { return }
//            DispatchQueue.main.async {
//                self.placeHolderVw?.isHidden = isVideoOn
//                if !isVideoOn, let placeHolder = self.placeHolderVw {
//                    self.bringSubviewToFront(placeHolder)
//                }
//            }
//        }
    }
    
    @MainActor
    func updateVideoTracks(remote track: VideoTrack?,placeHolderName: String) {

        placeHolderVw?.placeHolderName = placeHolderName
        placeHolderVw?.isHidden = (track != nil)

        videoView.attach(track: track)
    }

    
    
    func cleanup() {
        videoView.detach()
    
    }
    
    private func setupPlaceholder() {
        placeHolderVw?.removeFromSuperview()
        
        let view = VideoPipView(frame: .zero, placeHolderName: appName)
        view.isEnablePreview = false
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.isHidden = true
        
        addSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: leadingAnchor),
            view.trailingAnchor.constraint(equalTo: trailingAnchor),
            view.topAnchor.constraint(equalTo: topAnchor),
            view.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        self.placeHolderVw = view
        self.layoutIfNeeded()
    }
    
}

final class PiPVideoViewNew: UIView {
    
    private var processor: PiPFrameProcessorNew?
    
    //@MainActor
    //var onVideoStateChanged: ((Bool) -> Void)?
    
    override class var layerClass: AnyClass {
        AVSampleBufferDisplayLayer.self
    }
    
    @MainActor
    private var displayLayer: AVSampleBufferDisplayLayer {
        layer as! AVSampleBufferDisplayLayer
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        displayLayer.videoGravity = .resizeAspectFill
    }
    
    func attach(track: VideoTrack?) {
        detach()
        guard let track else {
            //onVideoStateChanged?(false)
            return
        }
        
        let processor = PiPFrameProcessorNew(displayLayer: displayLayer)
       // processor.onVideoStateChanged = onVideoStateChanged
        self.processor = processor
        track.add(videoRenderer: processor)
        print("attach--track",track.isMuted, track.source)
    }
    
    func detach() {
        processor?.detach()
        processor = nil
        //onVideoStateChanged?(false)
    }
}


final class PiPFrameProcessorNew: NSObject, VideoRenderer {
    
    private weak var displayLayer: AVSampleBufferDisplayLayer?
    private var lastFrameTime: CFTimeInterval = 0
    var onVideoStateChanged: ((Bool) -> Void)?
    
    init(displayLayer: AVSampleBufferDisplayLayer) {
        self.displayLayer = displayLayer
        
    }
    
    func detach() {
        displayLayer?.flushAndRemoveImage()
    }
    
    var isAdaptiveStreamEnabled: Bool { true }
    var adaptiveStreamSize: CGSize { .zero }
    
    func render(frame: LiveKit.VideoFrame) {
        guard let sampleBuffer = frame.toCMSampleBuffer() else { return }
        
        let now = CACurrentMediaTime()
        if now - lastFrameTime > 0.3 {
            onVideoStateChanged?(true)
            lastFrameTime = now
        }
        
        DispatchQueue.main.async {
            self.displayLayer?.setAffineTransform(CGAffineTransform(rotationAngle: frame.rotation.rotationAngle))
            self.displayLayer?.enqueue(sampleBuffer)
        }
    }
}


extension LiveKit.VideoRotation {
    var rotationAngle: CGFloat {
        switch self {
        case ._0: return 0
        case ._90: return .pi / 2
        case ._180: return .pi
        case ._270: return 3 * .pi / 2
        @unknown default: return 0
        }
    }
}
