//
//  WebRTCMsgReceiverTVC.swift
//  TapTap
//
//  Created by cqlm2 on 16/10/25.
//

import UIKit
import Kingfisher

class WebRTCMsgReceiverTVC: UITableViewCell {

    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var msgTxtVw: UITextView!
    @IBOutlet weak var dateTimeLbl: UILabel!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var msgBgVw: UIView!
    @IBOutlet weak var btnTranslate: UIButton!
    @IBOutlet weak var replyVw: UIView!
    @IBOutlet weak var replyLbl: UILabel!
    @IBOutlet weak var replyImgvw: UIImageView!
    
    var userImgURL: String?
    var onSeeMoreTapped: (() -> Void)?
    var isTranslationOn = false
    
    override func awakeFromNib() {
        super.awakeFromNib()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(handleTextViewTap(_:)))
        self.msgTxtVw.addGestureRecognizer(gesture)
        self.msgTxtVw.isUserInteractionEnabled = true
    }
    
    
    @objc private func handleTextViewTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: msgTxtVw)
        
        // Check if tap is on a link
        if let textPosition = msgTxtVw.closestPosition(to: location) {
            if let textRange = msgTxtVw.tokenizer.rangeEnclosingPosition(textPosition, with: .character, inDirection: .layout(.left)) {
                let startIndex = msgTxtVw.offset(from: msgTxtVw.beginningOfDocument, to: textRange.start)
                let attributedText = msgTxtVw.attributedText
                
                attributedText?.enumerateAttribute(.link, in: NSRange(location: startIndex, length: 1)) { value, range, stop in
                    if value != nil {
                        if let url = value as? URL, UIApplication.shared.canOpenURL(url) {
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                        return
                    }
                }
            }
        }
        
        // If not a link, trigger see more/less
        onSeeMoreTapped?()
    }
    
    var listing: OneToOneChat? {
        didSet {
            userImgVw.imageLoad3(imageUrl: userImgURL ?? "")
            let isoDate = Double(self.listing?.timestamp ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            dateTimeLbl.text = date.timeAgo()
            
            reactionVw.isHidden = (listing?.reactions != nil && listing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: listing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            
            let message = self.isTranslationOn ? (listing?.translatedText ?? "") : (listing?.message ?? "")
            let font = message.isSingleEmoji == true ? UIFont(name: "SpaceGrotesk-Light", size: 44) : UIFont(name: "SpaceGrotesk-Light", size: 16)
            btnTranslate.isHidden = message.isSingleEmoji == true
            msgBgVw.backgroundColor = message.isSingleEmoji == true ? .clear : AppColors.viewBGGrey.value
            configureExpand(textView: msgTxtVw, text: message, isExpanded: listing?.isExpanded ?? false, font: font ?? UIFont.systemFont(ofSize: 16), textColor: AppColors.whiteColor.value)
            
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
                
                dateTimeLbl.attributedText = finalString
            } else {
                dateTimeLbl.text = date.timeAgo()
            }

            
            reactionVw.isHidden = (groupMsgListing?.reactions != nil && groupMsgListing?.reactions != "") ? false : true
            let reactionsDict = parseReactions(from: groupMsgListing?.reactions ?? "")
            let emojis = reactionsDict.values.joined(separator: " ")
            reactionLbl.text = emojis
            
            let message = groupMsgListing?.message ?? ""
            let font = message.isSingleEmoji == true ? UIFont(name: "SpaceGrotesk-Light", size: 44) : UIFont(name: "SpaceGrotesk-Light", size: 16)
            btnTranslate.isHidden = message.isSingleEmoji == true
            msgBgVw.backgroundColor = message.isSingleEmoji == true ? .clear : AppColors.viewBGGrey.value
            configureExpand(textView: msgTxtVw, text: message, isExpanded: groupMsgListing?.isExpanded ?? false, font: font ?? UIFont.systemFont(ofSize: 16), textColor: AppColors.whiteColor.value)
            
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

