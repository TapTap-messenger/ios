//
//  WebRtcGroupCallCVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/12/25.
//

import UIKit
import LiveKit

class WebRtcGroupCallCVC: UICollectionViewCell {
    
    @IBOutlet weak var remoteView: UIView!
    @IBOutlet weak var userInfoVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var audioWaveImg: UIImageView!
    @IBOutlet weak var waveformView: WaveformView!

    let videoView: VideoView = {
        let v = VideoView()
        v.layoutMode = .fill
        v.backgroundColor = .darkGray
        v.clipsToBounds = true
        v.layer.cornerRadius = 10
        return v
    }()
    
    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        remoteView.addSubview(videoView)
        videoView.frame = remoteView.bounds
        videoView.mirrorMode = .auto
        videoView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        participant = nil
        userNameLbl.text = ""
        videoView.track = nil
        videoView.isEnabled = false
    }
    
    private func updateBorder(isVideoOn: Bool) {
        self.layer.borderWidth = isVideoOn ? 2 : 1
        self.layer.borderColor = AppColors.yellowNew.value.cgColor
        self.layer.cornerRadius = 10
    }
    
    // MARK: - Participant
    weak var participant: Participant? {
        didSet {
            guard oldValue !== participant else { return }
            
            // Cleanup old participant
            if let oldValue {
                oldValue.remove(delegate: self)
                videoView.track = nil
            }
            
            // Attach new participant
            if let participant {
                participant.add(delegate: self)
                userNameLbl.text = participant.name
                updateUserInfo()
                refreshParticipantState()
                setNeedsLayout()
            }
        }
    }
    
    private func updateUserInfo() {
        
        guard
            let metadata = participant?.metadata,
            let data = metadata.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let imageUrl = json["image"] as? String,
            let userName = json["name"] as? String
        else { return }
        userImgVw.imageLoad3(imageUrl: userImageURL + imageUrl)
        userNameLbl.text = userName
    }
    
    // MARK: - Video Track
    
    private func updateVideoUI(isVideoOn: Bool) {
        videoView.isHidden = !isVideoOn
        userInfoVw.isHidden = isVideoOn
    }
    
    private func updateAudioUI(isMuted: Bool) {
        print("micMuteIcon.isHidden")
        // micMuteIcon.isHidden = !isMuted
    }
    
    private func refreshParticipantState() {
        guard let participant else { return }
        
        // VIDEO
        let videoPub = participant.videoTracks
            .first(where: { $0.source == .camera })
        
        let hasVideo =
        videoPub?.isSubscribed == true &&
        videoPub?.isMuted == false &&
        videoPub?.track != nil

        if hasVideo {
            if let track = videoPub?.track as? VideoTrack {
                videoView.track = track
                
            } else {
                videoView.track = nil
            }
            
        } else {
            videoView.track = nil
        }
        
        updateVideoUI(isVideoOn: hasVideo)
        
        updateBorder(isVideoOn: hasVideo)
        

        if !hasVideo {
            updateUserInfo()
        }
        
        // AUDIO
        let isAudioMuted = participant.audioTracks
            .first(where: { $0.source == .microphone })?
            .isMuted ?? false
        
        updateAudioUI(isMuted: isAudioMuted)
    }
    
    
    func startWaveAnimation(view: UIImageView, audioLevel: Float) {
        
        view.layer.removeAllAnimations()
        
        let animation = CABasicAnimation(keyPath: "transform.scale.y")
        animation.fromValue = 0.5
        animation.toValue = 1.5
        animation.duration = 0.4
        animation.autoreverses = true
        animation.repeatCount = .infinity
        
        view.layer.add(animation, forKey: "equalizer")
    }

    func stopWaveAnimation(view: UIImageView) {
        view.layer.removeAllAnimations()
        view.transform = .identity
    }
    
    func disableVideoRendering() {
        videoView.track = nil
        videoView.isHidden = true
        updateVideoUI(isVideoOn: false)
    }
    
    
}

extension WebRtcGroupCallCVC: ParticipantDelegate {
    
    func participant(_ participant: RemoteParticipant, didSubscribeTrack publication: RemoteTrackPublication) {
        guard participant.identity == self.participant?.identity else { return }
        DispatchQueue.main.async { [weak self] in
            self?.refreshParticipantState()
        }
    }
    
    func participant(_ participant: RemoteParticipant, didUnsubscribeTrack publication: RemoteTrackPublication) {
        guard participant.identity == self.participant?.identity else { return }
        DispatchQueue.main.async { [weak self] in
            self?.refreshParticipantState()
        }
    }
    
    func participant(_ participant: Participant, didUpdateIsSpeaking isSpeaking: Bool) {
        guard participant.identity == self.participant?.identity else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
           
            if isSpeaking {
                waveformView.update(audioLevel: participant.audioLevel)
               // self.startWaveAnimation(view: self.audioWaveImg, audioLevel: participant.audioLevel)
            } else {
                waveformView.update(audioLevel: 0)
               // self.stopWaveAnimation(view: self.audioWaveImg)
            }
        }
    }
    
    func participant(_ participant: Participant, trackPublication: TrackPublication, didUpdateIsMuted isMuted: Bool) {
        guard participant.identity == self.participant?.identity else { return }
        DispatchQueue.main.async { [weak self] in
            self?.refreshParticipantState()
        }
    }
}

