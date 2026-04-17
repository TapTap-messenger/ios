//
//  ReceiverAudioTVC.swift
//  TapTap
//
//  Created by cqlm2 on 08/05/24.
//

import UIKit
import DSWaveformImage

class ReceiverAudioTVC: UITableViewCell {
    
    @IBOutlet weak var playPauseBtn: UIButton!
    @IBOutlet var waveformImageView: UIImageView!
    @IBOutlet var playbackWaveformImageView: UIImageView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    
    private let waveformImageDrawer = WaveformImageDrawer()
    private var audioURL:URL? = nil
    var currentTime:Double=0.0
    var onStopPlayTap: ((URL,Bool) -> ())?
    var onStopPlayer: (() -> ())?
    var audioTimer: Timer?
    var activityIndicator: UIActivityIndicatorView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupActivityIndicator()
    }
    
    private func setupActivityIndicator() {
            activityIndicator = UIActivityIndicatorView(style: .medium)
            activityIndicator.translatesAutoresizingMaskIntoConstraints = false
            activityIndicator.color = AppColors.yellowNew.value
            contentView.addSubview(activityIndicator)

            // Center the activity indicator on the playPauseButton
            NSLayoutConstraint.activate([
                activityIndicator.centerXAnchor.constraint(equalTo: playPauseBtn.centerXAnchor),
                activityIndicator.centerYAnchor.constraint(equalTo: playPauseBtn.centerYAnchor)
            ])
        }
    
    func showActivityIndicator() {
        playPauseBtn.isHidden = true
           activityIndicator.startAnimating()
       }

       func hideActivityIndicator() {
           playPauseBtn.isHidden = false
           activityIndicator.stopAnimating()
       }
    
    
    
    func updateProgressWaveform(_ progress: Double) {
       let fullRect = playbackWaveformImageView.bounds
       let newWidth = Double(fullRect.size.width) * progress
       
       let maskLayer = CAShapeLayer()
       let maskRect = CGRect(x: 0.0, y: 0.0, width: newWidth, height: Double(fullRect.size.height))
       
       let path = CGPath(rect: maskRect, transform: nil)
       maskLayer.path = path
       self.playbackWaveformImageView.isHidden = false
       playbackWaveformImageView.layer.mask = maskLayer
        
       if progress>=1 {
           DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
               self.audioTimer?.invalidate()
               self.playPauseBtn.isSelected=false
               self.playbackWaveformImageView.isHidden = true
               self.currentTime = 0.0
               self.onStopPlayer?()
           }
       }
   }
   
    func updateWaveformImages() {

           
       if let audiourl = audioURL {
           
           
           waveformImageDrawer.waveformImage(fromAudioAt: audiourl,
                                             size: playbackWaveformImageView.bounds.size,
                                            style: .striped,
                                            position: .middle) { [weak self] image in
               guard let self = self else { return }
               // need to jump back to main queue
               DispatchQueue.main.async {
                   if self.playPauseBtn.isSelected {
                       self.waveformImageView.image = image?.withTintColor(UIColor.lightText)
                       self.playbackWaveformImageView.image = image?.withTintColor(AppColors.yellowNew.value, renderingMode: .alwaysOriginal)
                       self.playbackWaveformImageView.isHidden = false
                   } else {
                       self.waveformImageView.image = UIImage(named: "voicenote")?.withTintColor(UIColor.lightText, renderingMode: .alwaysOriginal)
                       self.playbackWaveformImageView.isHidden = true
                   }
               }
           }
           
           
//           waveformImageDrawer.waveformImage(
//               fromAudioAt: audiourl,
//               with: .init(size: playbackWaveformImageView.bounds.size, style: .striped(.init(color: .white,width: 2,spacing: 1)))
//           ) { image in
//               
//               DispatchQueue.main.async {
//                   if self.playPauseBtn.isSelected {
//                       self.waveformImageView.image = image
//                       self.playbackWaveformImageView.image = image?.withTintColor(UIColor(named: "appColor")!, renderingMode: .alwaysOriginal)
//                       self.playbackWaveformImageView.isHidden = true
//                   } else {
//                       self.waveformImageView.image = UIImage(named: "voiceNote")?.withTintColor(UIColor.lightText, renderingMode: .alwaysOriginal)
//                       self.playbackWaveformImageView.isHidden = true
//                   }
//               }
//           }
       }
   }

    func setUpData(data:GetMessageModelElement,userImgURL: String) {
        userImgVw.imageLoad2(imageUrl: userImgURL)
        reactionVw.isHidden = (data.reactions?.count == 0 || data.reactions == nil) ? true : false
        reactionLbl.text = data.reactions?.map({$0.reaction ?? ""}).joined()
        self.waveformImageView.image = UIImage(named: "voicenote")?.withTintColor(UIColor.lightText, renderingMode: .alwaysOriginal)
        self.playbackWaveformImageView.isHidden = false
//        if let url = URL(string: (Socket_Image_Base_Url)+(data.message ?? "")) {
//            let asset = AVAsset(url: url)
//            let assetDuration = asset.duration
//            let durationInSeconds = CMTimeGetSeconds(assetDuration)
//            self.durationLbl.text = formatTime(durationInSeconds)
//        }
        
        if let audio = data.message, audio != "",let url = URL(string: data.audioUrl ?? "") {
            playPauseBtn.isSelected = data.isPlaying ?? false
            audioURL = url
            self.updateWaveformImages()
            makeTimer()
        }
    }
    func formatTime(_ duration: Double) -> String {
            let minutes = Int(duration) / 60
            let seconds = Int(duration) % 60
            return String(format: "%d:%02d", minutes, seconds)
        }


    @IBAction func btnPlayAction(_ sender: Any) {
//        guard let url = audioURL else {return}
//        playPauseBtn.isSelected = !playPauseBtn.isSelected
//        if audioTimer != nil {
//            currentTime=0.0
//            audioTimer!.invalidate()
//        }
//
//        
//        onStopPlayTap?(url,playPauseBtn.isSelected)
    }
    
    func makeTimer() {
        // This function sets up the timer.
        if audioTimer != nil {
            currentTime=0.0
            audioTimer!.invalidate()
        }
        
        audioTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(onTimer(timer:)), userInfo: nil, repeats: true)
        
    }
    
    @objc func onTimer(timer: Timer) {
        
        // Check the audioPlayer, it's optinal remember. Get the current time and duration
        guard let duration = MusicPlayerManager.shared.player?.duration else {
            return
        }
        if isChatActive {
            if playPauseBtn.isSelected {
                //MusicPlayer.player.player?.play()
                currentTime = currentTime+1.0
                let secs = currentTime
                let percentCompleted = secs / duration
                
                DispatchQueue.main.async {
                    self.updateProgressWaveform(Double(percentCompleted))
                }
            } else {
                playPauseBtn.isSelected=false
                currentTime=0.0
                audioTimer!.invalidate()
            }
        }
        else {
            playPauseBtn.isSelected=false
            currentTime=0.0
            audioTimer!.invalidate()
        }
    }
    
    

}
