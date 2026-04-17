//
//  NewStoryViewCVC.swift
//  TapTap
//
//  Created by cqlm2 on 29/05/25.
//

import UIKit
import AVFoundation
import IQKeyboardManagerSwift

class NewStoryViewCVC: UICollectionViewCell , UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return storyCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = progressCollVw.dequeueReusableCell(withReuseIdentifier: "StoryViewCountCVC", for: indexPath) as? StoryViewCountCVC else {
            return UICollectionViewCell()
        }
        cell.progressView.layer.cornerRadius = 2
        cell.progressView.backgroundColor = storyIndex == indexPath.row ? AppColors.yellowNew.value : UIColor.lightGray
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (Int(collectionView.frame.size.width) / storyCount) - 10 , height: 4)
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var imgUser: UIImageView!
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var imgThumbNail: UIImageView!
    
    @IBOutlet weak var videoPlayer: UIView!
    @IBOutlet weak var btnBack: UIButton!
    //@IBOutlet weak var heightConstraint : NSLayoutConstraint!
    
    @IBOutlet weak var tfEnterMessage: UITextField!
    @IBOutlet weak var btnSend: UIButton!
    @IBOutlet weak var btnReaction: UIButton!
    @IBOutlet weak var btnShareStory: UIButton!
    @IBOutlet weak var btnSendCoin: UIButton!
    @IBOutlet weak var bottomConstraint : NSLayoutConstraint!
    @IBOutlet weak var commentVw: UIView!
    @IBOutlet weak var btnReport: UIButton!
    @IBOutlet weak var progressCollVw: UICollectionView!
    @IBOutlet weak var txtFldBgVw: UIView!
    
    //MARK: - VARIABELS
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    var callBackBack : (()->())?
    var loaderCallBack : ((Bool)->())?
    
    var storyCount = 0
    var storyIndex = 0
    var storyData : StoryModelLocal? {
        didSet {
            storyCount = storyData?.storyCount ?? 0
            storyIndex = storyData?.storyIndex ?? 0
            progressCollVw.reloadData()
        }
    }
    //MARK: - FUNCTION
    
    override func awakeFromNib() {
        super.awakeFromNib()
        btnSendCoin.isHidden = true
        btnSend.isHidden = true
        btnReaction.isHidden = false
        btnShareStory.isHidden = false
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
        print(videoURL)
        self.player = AVPlayer(url: videoURL)
        self.playerLayer = AVPlayerLayer(player: self.player)
        self.playerLayer?.frame = self.contentView.bounds
        self.playerLayer?.videoGravity = AVLayerVideoGravity.resizeAspectFill
        self.videoPlayer.layer.addSublayer(self.playerLayer ?? AVPlayerLayer())
        //self.contentView.layer.addSublayer(self.playerLayer ?? AVPlayerLayer())
        //self.contentView.bringSubviewToFront(self.videoPlayer)
        self.loaderCallBack?(true)
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: self.player?.currentItem, queue: .main) { [weak self] _ in
            self?.player?.seek(to: CMTime.zero) // Reset the player to the beginning
            self?.player?.play()
        }
        self.player?.play()
        self.player?.addObserver(self, forKeyPath: "status", options: [.new, .initial], context: nil)
         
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

extension NewStoryViewCVC {
    
     func keyboardHandling(){
         IQKeyboardManager.shared.disabledToolbarClasses.append(NewStoryViewVC.self)
         IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(NewStoryViewVC.self)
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
