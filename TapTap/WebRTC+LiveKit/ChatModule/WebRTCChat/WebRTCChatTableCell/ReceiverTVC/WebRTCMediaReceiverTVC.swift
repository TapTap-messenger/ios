//
//  WebRTCMediaReceiverTVC.swift
//  TapTap
//
//  Created by cqlm2 on 16/10/25.
//

import UIKit
import Kingfisher

class WebRTCMediaReceiverTVC: UITableViewCell {
    
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var replyVw: UIView!
    @IBOutlet weak var replyLbl: UILabel!
    @IBOutlet weak var replyImgvw: UIImageView!
    
    var userImgURL: String?
    
    var listing: OneToOneChat? {
        didSet {
            let isoDate = Double(self.listing?.timestamp ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDateTime.text = date.timeAgo()
            reactionVw.isHidden = (listing?.reactions != nil && listing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: listing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            playIcon.isHidden = listing?.messageType == 2 ? true : false
            if listing?.messageType == 2 {
                img.image = UIImage(data: listing?.chatImage ?? Data())
            } else {
                if let chatVideo = listing?.chatVideo,let videoURL = VideoHelper.url(for: chatVideo) {
                    img.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
                } else {
                    img.image = UIImage(named: "placeholder (1)")
                }
                
            }
            
            userImgVw.imageLoad3(imageUrl: userImgURL ?? "")
            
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
            userImgVw.imageLoad3(imageUrl: groupMsgListing?.senderImage ?? "")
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
                
                lblDateTime.attributedText = finalString
            } else {
                lblDateTime.text = date.timeAgo()
            }

            reactionVw.isHidden = (groupMsgListing?.reactions != nil && groupMsgListing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: groupMsgListing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            playIcon.isHidden = groupMsgListing?.messageType == 2 ? true : false
            if groupMsgListing?.messageType == 2 {
                img.image = UIImage(data: groupMsgListing?.groupImage ?? Data())
            } else {
                if let groupVideo = groupMsgListing?.groupVideo,let videoURL = VideoHelper.url(for: groupVideo) {
                    img.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
                } else {
                    img.image = UIImage(named: "placeholder (1)")
                }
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
}

