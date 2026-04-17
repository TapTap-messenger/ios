//
//  LiveKitPIPManager.swift
//  TapTap
//
//  Created by cqlm2 on 26/02/26.
//

import UIKit
import AVFoundation
import AVKit
import LiveKit
import CoreMedia
import CoreVideo


protocol LiveKitPIPManagerDelegate: AnyObject {
    func willStartPictureInPicture()
    func willStopPictureInPicture()
}

final class LiveKitPIPManager: NSObject, RoomDelegate {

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
    

    
    static let shared = LiveKitPIPManager()
    weak var delegate: LiveKitPIPManagerDelegate?
    var callVC: LiveKitCallVC?
    private var pipController: AVPictureInPictureController?
    var callType: LiveKitCallMode = .video
    weak var room: Room?
    weak var localVideoTrack: LocalVideoTrack?
    private var pipContainerView: PiPContainerViewNew?
    private var currentSpeakerSid: Participant.Sid?
    
    var isActive: Bool {
        pipController?.isPictureInPictureActive ?? false
    }
  
    func setup(sourceView: UIView, room: Room?) {
        self.room = room
        
        if let room = room {
            room.add(delegate: self)
        }
        
        let callViewController = AVPictureInPictureVideoCallViewController()
        
        callViewController.preferredContentSize = CGSize(width: 130, height: 160)
        callViewController.view.layoutIfNeeded()
        let pipContentSource = AVPictureInPictureController.ContentSource(activeVideoCallSourceView: sourceView, contentViewController: callViewController)
        
        let pipController = AVPictureInPictureController(contentSource: pipContentSource)
        
        pipController.canStartPictureInPictureAutomaticallyFromInline = true
        pipController.delegate = self
        self.pipController = pipController
    }
    
    func updateRoom(_ room: Room) {
        self.room = room
        room.add(delegate: self)
        
        // If PiP is already active, refresh the PiP content immediately now that
        // we have a room (otherwise we may stay on the "Connecting..." placeholder).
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
        
        // If PiP is already active and we previously had no local track yet
        // (e.g. LiveKit room connected but camera enabled later), refresh now.
        guard pipController?.isPictureInPictureActive == true else { return }
        Task { @MainActor in
            handleNoParticipants()
        }
    }
    
    func start() {
        guard let pipController = pipController else {
            print("PiP controller not initialized")
            return
        }
        
        guard pipController.isPictureInPicturePossible else {
            print("PiP not possible")
            return
        }
        
        guard !pipController.isPictureInPictureActive else {
            print("PiP already active")
            return
        }
        
        pipController.startPictureInPicture()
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

extension LiveKitPIPManager: AVPictureInPictureControllerDelegate {
    
    func pictureInPictureControllerWillStartPictureInPicture(_ controller: AVPictureInPictureController) {
        guard let vc = controller.contentSource?.activeVideoCallContentViewController else { return }
        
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
            let name = callVC?.otherUserName ?? "Connecting..."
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
    
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: any Error) {
        print("failedToStartPictureInPictureWithError--", error)
    }
    
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("pictureInPictureControllerDidStartPictureInPicture--")
        
    }
}

