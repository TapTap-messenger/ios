//
//  WebRTCAudioReceiverTVC.swift
//  TapTap
//
//  Created by cqlm2 on 13/10/25.
//

import UIKit
import AVFoundation
import Kingfisher

class WebRTCAudioReceiverTVC: UITableViewCell {

    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var trackSlider: UISlider!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var dateTimeLbl: UILabel!
    @IBOutlet weak var replyVw: UIView!
    @IBOutlet weak var replyLbl: UILabel!
    @IBOutlet weak var replyImgvw: UIImageView!
    
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    private var audioURL: URL?
    var userImgURL: String?
    
    override  func awakeFromNib() {
        super.awakeFromNib()
        trackSlider.setThumbImage(UIImage(systemName: "circle.fill")?.withTintColor(AppColors.yellowNew.value, renderingMode: .alwaysOriginal), for: .normal)
        trackSlider.setThumbImage(UIImage(systemName: "circle.fill")?.withTintColor(AppColors.yellowNew.value, renderingMode: .alwaysOriginal), for: .highlighted)
    }
    
    // MARK: - Lifecycle
    override func prepareForReuse() {
        super.prepareForReuse()
        stopAudioPlayback()
        audioPlayer = nil
        audioURL = nil
    }
    
    
    var listing: OneToOneChat? {
        didSet {
            let isoDate = Double(self.listing?.timestamp ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            dateTimeLbl.text = date.timeAgo()
            reactionVw.isHidden = (listing?.reactions != nil && listing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: listing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            self.userImgVw.imageLoad3(imageUrl: userImgURL ?? "")
            if let chatAudio = listing?.chatAudio,let fileURL = AudioHelper.url(for: chatAudio) {
                self.audioURL = fileURL
            }
            
            if let replyID = listing?.replyToId, !replyID.isEmpty {
               if let msgObj = CoreDataHelper.shared.getSingleMessage(by: replyID) {
                   self.replyVw.isHidden = false
                   switch msgObj.messageType {
                   case 1:
                       self.replyImgvw.isHidden = true
                       self.replyLbl.text = msgObj.message ?? ""
                   case 2:
                       self.replyImgvw.isHidden = false
                       self.replyImgvw.image = UIImage(data: msgObj.chatImage ?? Data())
                       self.replyLbl.text = "\u{2B12} Photo"
                   case 3:
                       self.replyImgvw.isHidden = false
                       self.replyLbl.text = "\u{25B6} Video"
                       if let chatVideo = msgObj.chatVideo, let videoURL = VideoHelper.url(for: chatVideo) {
                           self.replyImgvw.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
                       } else {
                           self.replyImgvw.image = UIImage(named: "placeholder (1)")
                       }
                   case 4:
                       self.replyLbl.text = "\u{266A} Audio"
                       self.replyImgvw.isHidden = true
                   case 5:
                       self.replyLbl.text = "📄 PDF"
                       self.replyImgvw.isHidden = true
                   default:
                       break
                   }
               } else {
                   self.replyVw.isHidden = true
               }
                
            } else {
                self.replyVw.isHidden = true
            }

            
        }
    }
    
    var groupMsgListing: GroupMessageEntity? {
        didSet {
            let isoDate = Double(self.groupMsgListing?.timestamp ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            let isPinned = groupMsgListing?.isPinned ?? false
            if isPinned {
                let attachment = NSTextAttachment()
                attachment.image = UIImage(systemName: "pin.fill")?.withTintColor(.white)
                attachment.bounds = CGRect(x: 0, y: -2, width: 12, height: 12)
                let imageString = NSAttributedString(attachment: attachment)
                let textString = NSAttributedString(string: " \(date.timeAgo())")

                let finalString = NSMutableAttributedString()
                finalString.append(textString)
                finalString.append(imageString)

                dateTimeLbl.attributedText = finalString
            } else {
                dateTimeLbl.text = date.timeAgo()
            }

            reactionVw.isHidden = (groupMsgListing?.reactions != nil && groupMsgListing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: groupMsgListing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            self.userImgVw.imageLoad3(imageUrl: groupMsgListing?.senderImage ?? "")
            if let chatAudio = groupMsgListing?.groupAudio,let fileURL = AudioHelper.url(for: chatAudio) {
                self.audioURL = fileURL
            }
            
            if let replyID = groupMsgListing?.replyToId, !replyID.isEmpty {
               if let msgObj = CoreDataHelper.shared.getSingleGroupMessage(by: replyID) {
                   self.replyVw.isHidden = false
                   switch msgObj.messageType {
                   case 1:
                       self.replyImgvw.isHidden = true
                       self.replyLbl.text = msgObj.message ?? ""
                   case 2:
                       self.replyImgvw.isHidden = false
                       self.replyImgvw.image = UIImage(data: msgObj.groupImage ?? Data())
                       self.replyLbl.text = "\u{2B12} Photo"
                   case 3:
                       self.replyImgvw.isHidden = false
                       self.replyLbl.text = "\u{25B6} Video"
                       if let chatVideo = msgObj.groupVideo, let videoURL = VideoHelper.url(for: chatVideo) {
                           self.replyImgvw.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
                       } else {
                           self.replyImgvw.image = UIImage(named: "placeholder (1)")
                       }
                   case 4:
                       self.replyLbl.text = "\u{266A} Audio"
                       self.replyImgvw.isHidden = true
                   case 5:
                       self.replyLbl.text = "📄 PDF"
                       self.replyImgvw.isHidden = true
                   default:
                       break
                   }
               } else {
                   self.replyVw.isHidden = true
               }
                
            } else {
                self.replyVw.isHidden = true
            }

            
        }
    }
    
    
    private func prepareAudioPlayer() {
        guard let url = audioURL else { return }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.delegate = self
            trackSlider.minimumValue = 0
            trackSlider.maximumValue = Float(audioPlayer?.duration ?? 0)
            trackSlider.value = 0
        } catch {
            print("Failed to load audio: \(error.localizedDescription)")
        }
    }
    
    
    
    // MARK: - Actions
    @IBAction func btnPlayTapped(_ sender: UIButton) {
        WebRTCAudioPlayManager.shared.setCurrentCell(self)
        
        if audioPlayer == nil {
            prepareAudioPlayer()
        }
        
        guard let player = audioPlayer else { return }
        
        // Configure audio session
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.allowBluetooth])
            try session.setActive(true)
        } catch {
            print("Audio session setup failed: \(error.localizedDescription)")
        }
        
        if player.isPlaying {
            player.pause()
            btnPlay.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
            stopTimer()
        } else {
            player.play()
            btnPlay.setImage(UIImage(systemName: "pause.circle.fill"), for: .normal)
            startTimer()
        }
    }
    
    
    // MARK: - Helpers
    func stopAudioPlayback() {
        if audioPlayer?.isPlaying == true {
            audioPlayer?.stop()
        }
        btnPlay.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
        trackSlider.value = 0
        stopTimer()
    }
    
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.audioPlayer else { return }
            self.trackSlider.value = Float(player.currentTime)
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    
}

extension WebRTCAudioReceiverTVC: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        btnPlay.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
        trackSlider.value = 0
        stopTimer()
        WebRTCAudioPlayManager.shared.stopCurrentAudio()
    }
}
