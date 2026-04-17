//
//  ScrollVideoAndImageTVC.swift
//  TapTap
//
//  Created by CQL on 02/08/23.
//

import UIKit
import AVFoundation
import IQKeyboardManagerSwift

class ScrollVideoAndImageTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    
    @IBOutlet weak var imgThumbNail: UIImageView!
    @IBOutlet weak var videoPlayer: UIView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var heightConstraint : NSLayoutConstraint!
    @IBOutlet weak var tfEnterMessage: UITextField!
    @IBOutlet weak var btnSend: UIButton!
    @IBOutlet weak var btnReaction: UIButton!
    @IBOutlet weak var btnFrndReq: UIButton!
    @IBOutlet weak var bottomConstraint : NSLayoutConstraint!
    @IBOutlet weak var commentVw: UIView!
    @IBOutlet weak var reportBtn: UIButton!
    @IBOutlet weak var sendCoinBtn: UIButton!
    @IBOutlet weak var txtfieldBgVw: UIView!
    
    //MARK: - VARIABELS
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    
    //MARK: - VARIABLES
    var callBackBack : (()->())?
    var loaderCallBack : ((Bool)->())?
    //MARK: - FUNCTION
    override func awakeFromNib() {
        super.awakeFromNib()
        
        sendCoinBtn.isHidden = true
        btnSend.isHidden = true
        btnReaction.isHidden = false
        btnFrndReq.isHidden = false
    }
    
    func stopPlayer(onSuccess:@escaping () -> Void) {
        guard let player = self.player else {
            onSuccess()
            return
        }
        player.pause()
        onSuccess()
    }
    
    func PlayVideo(url:String) {
        imgThumbNail.isHidden = true
        videoPlayer.isHidden = false
        videoPlayer.backgroundColor = .clear
        self.contentView.backgroundColor = .black
        guard let videoURL = URL(string: url) else { return }
        self.player = AVPlayer(url: videoURL)
        self.playerLayer = AVPlayerLayer(player: self.player)
        self.playerLayer?.frame = self.contentView.bounds
        self.playerLayer?.videoGravity = AVLayerVideoGravity.resizeAspectFill
        self.videoPlayer.layer.addSublayer(self.playerLayer ?? AVPlayerLayer())
       
        self.loaderCallBack?(true)
        
        self.player?.addObserver(self, forKeyPath: "status", options: [.new, .initial], context: nil)
        
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: self.player?.currentItem, queue: .main) { [weak self] _ in
            self?.player?.seek(to: CMTime.zero)
            self?.player?.play()
        }
        self.player?.play()

    }
    
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            if keyPath == "status" {
                if let status = self.player?.status {
                    switch status {
                    case .readyToPlay:
                        print("AVPlayer is ready to play")
                        self.loaderCallBack?(false)
                    case .failed:
                        print("AVPlayer failed to load")
                    case .unknown:
                        print("AVPlayer status is unknown")
                    @unknown default:
                        print("Unknown AVPlayer status")
                    }
                }
            }
        }
    
    
    func pauseVideo() {
        player?.pause()
    }
    func initializePlayer(with videoURL: URL) {
        player = AVPlayer(url: videoURL)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspectFill
        playerLayer?.frame = videoPlayer.bounds
        
        if let playerLayer = playerLayer {
            videoPlayer.layer.addSublayer(playerLayer)
        }
        
        player?.play()
        imgThumbNail.isHidden = true
    }
    
    //MARK: - ACTION
    @IBAction func btnBackAction(_ sender: UIButton) {
        callBackBack?()
    }
}

extension ScrollVideoAndImageTVC {
    
     func keyboardHandling() {
         IQKeyboardManager.shared.disabledToolbarClasses.append(ScrollVideoAndImageVC.self)
         IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(ScrollVideoAndImageVC.self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        self.bottomConstraint.constant = 0
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
           
            switch UIScreen.main.nativeBounds.height {
            case 1136,1334,1920, 2208:
                self.bottomConstraint.constant = (keyboardSize.height - 6)
            case 2436,2688,1792:
                self.bottomConstraint.constant = (keyboardSize.height - 30)
            default:
                self.bottomConstraint.constant = (keyboardSize.height - 30)
            }
            self.contentView.layoutIfNeeded()
            self.contentView.setNeedsLayout()
        }
    }
    
    
}
