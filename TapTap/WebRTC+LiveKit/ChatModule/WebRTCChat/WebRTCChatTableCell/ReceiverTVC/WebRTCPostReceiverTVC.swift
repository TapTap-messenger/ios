//
//  WebRTCPostReceiverTVC.swift
//  TapTap
//
//  Created by cqlm2 on 07/01/26.
//

import UIKit
import Kingfisher

class WebRTCPostReceiverTVC: UITableViewCell {
    
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var msgVw: UIView!
    @IBOutlet weak var msgLbl: UILabel!
    @IBOutlet weak var postReactionLbl: UILabel!
    @IBOutlet weak var postReactionVw: UIView!
    @IBOutlet weak var postTypeIcon: UIImageView!
    
    var userImgURL: String?
    var listing: OneToOneChat? {
        didSet {
            let isoDate = Double(self.listing?.timestamp ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDateTime.text = date.timeAgo()
            userImgVw.imageLoad3(imageUrl: userImgURL ?? "")
            reactionVw.isHidden = (listing?.reactions != nil && listing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: listing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            
            let message = listing?.message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            
            msgVw.isHidden = true
            postReactionVw.isHidden = true
            
            if !message.isEmpty {
                if message.isSingleEmoji {
                    postReactionVw.isHidden = false
                    postReactionLbl.text = message
                } else {
                    msgVw.isHidden = false
                    msgLbl.text = message
                }
            }
            
            postTypeIcon.image = (listing?.messageType == 6) ? UIImage(named: "reelImage") : (listing?.messageType == 7) ? UIImage(named: "reelIcon") : UIImage(named: "storyIcon")
            
            if listing?.messageType == 6 || listing?.messageType == 8 {
                img.imageLoad3(imageUrl: listing?.mediaPostUrl ?? "")
                playIcon.isHidden = true
            } else {
                playIcon.isHidden = false
                guard let url = URL(string:(listing?.mediaPostUrl ?? "")) else { return }
                img.kf.setImage(with: AVAssetImageDataProvider(assetURL: url, seconds: 2),placeholder: UIImage(named: "no-image"))
            }
            
        }
    }
    
    
}
