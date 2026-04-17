//
//  ChatSenderTVC.swift
//  TapTap
//
//  Created by cql136 on 16/08/22.
//

import UIKit

class ChatSenderTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var replyUserImgVw: UIImageView!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var lblText: UILabel!
    @IBOutlet weak var msgBGview: UIView!
    @IBOutlet weak var repliedMsgBGview: UIView!
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var trailingConstraint: NSLayoutConstraint!
    @IBOutlet weak var mediaIVM: UIImageView!
    @IBOutlet weak var seenImgVw: UIImageView!
    @IBOutlet weak var replyLbl: UILabel!
    @IBOutlet weak var replyImgVw: UIImageView!
    @IBOutlet weak var replyMsgLbl: UILabel!
    @IBOutlet weak var replyTimeLbl: UILabel!
    @IBOutlet weak var editImgVw: UIImageView!
    
    @IBOutlet weak var msgReactionLbl: UILabel!
    @IBOutlet weak var msgReactionVw: UIView!
    @IBOutlet weak var replyMsgReactionLbl: UILabel!
    @IBOutlet weak var replyMsgReactionVw: UIView!
    @IBOutlet weak var stackVw: UIStackView!
    //MARK: - LIFE CYCLE
    
    var listChatDataLink : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            trailingConstraint.constant = 16
            userImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
            msgReactionVw.isHidden = (listChatDataLink?.reactions?.count == 0 || listChatDataLink?.reactions == nil) ? true : false
            msgReactionLbl.text = listChatDataLink?.reactions?.map({$0.reaction ?? ""}).joined()
            editImgVw.isHidden = listChatDataLink?.msgType == 10 ? false : true
            msgBGview.backgroundColor = AppColors.yellowNew.value
            let font = UIFont(name: "SpaceGrotesk-Light", size: 16)
            let underlineAttribute: [NSAttributedString.Key: Any] = [
                        .underlineStyle: NSUnderlineStyle.thick.rawValue,
                        .font: font as Any]
            let underlineAttributedString = NSAttributedString(string: listChatDataLink?.message ?? "", attributes: underlineAttribute)
            lblText.attributedText = underlineAttributedString
            
            seenImgVw.image = listChatDataLink?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
            let isoDate = Double(self.listChatDataLink?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDateTime.text = date.timeAgo()
            mediaIVM.isHidden = true
            
        }
    }
    
    
    var listChatData : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            userImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
            msgReactionVw.isHidden = (listChatData?.reactions?.count == 0 || listChatData?.reactions == nil) ? true : false
            msgReactionLbl.text = listChatData?.reactions?.map({$0.reaction ?? ""}).joined()
            editImgVw.isHidden = listChatData?.msgType == 10 ? false : true
            msgBGview.backgroundColor = listChatData?.message?.containsOnlyEmoji == true ? .clear : AppColors.yellowNew.value
            stackVw.backgroundColor = listChatData?.message?.containsOnlyEmoji == true ? AppColors.yellowNew.value : .clear
            seenImgVw.image = listChatData?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
            let isoDate = Double(self.listChatData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDateTime.text = date.timeAgo()
            mediaIVM.isHidden = true
            
            
            self.trailingConstraint.constant = 16
            let font = self.listChatData?.message?.containsOnlyEmoji == true ? UIFont(name: "SpaceGrotesk-Light", size: 44) : UIFont(name: "SpaceGrotesk-Light", size: 16)
            self.lblText.font = font
            configureExpand(label: lblText, text: listChatData?.message ?? "", isExpanded: listChatData?.isExpanded ?? false)
            
        }
    }
    
    var listChatData1 : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            userImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
            msgReactionVw.isHidden = (listChatData1?.reactions?.count == 0 || listChatData1?.reactions == nil) ? true : false
            msgReactionLbl.text = listChatData1?.reactions?.map({$0.reaction ?? ""}).joined()
            editImgVw.isHidden = true
            
            let font =  UIFont(name: "SpaceGrotesk-Light", size: 16)
            self.lblText.font = font
            
            lblText.text = listChatData1?.message ?? ""
            let isoDate = Double(self.listChatData1?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDateTime.text = date.timeAgo()
            seenImgVw.image = listChatData1?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
            if listChatData1?.msgType == 2 {
                mediaIVM.image = UIImage(named:"ic_pdf")!
            } else {
                mediaIVM.image = UIImage(named:"ic_playbutton")!
            }
            mediaIVM.isHidden = false
            trailingConstraint.constant = 40
        }
    }
    
    
    var listChatData2 : GetMessageModelElement? { 
        didSet {
            layoutIfNeeded()
            let isoDate = Double(self.listChatData2?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            replyTimeLbl.text = date.timeAgo()
            replyMsgReactionVw.isHidden = (listChatData2?.reactions?.count == 0 || listChatData2?.reactions == nil) ? true : false
            replyMsgReactionLbl.text = listChatData2?.reactions?.map({$0.reaction ?? ""}).joined()
            replyUserImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
            
            seenImgVw.image = listChatData2?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
            if listChatData2?.quoteMessage?.hasSuffix(".jpeg") == true || listChatData2?.quoteMessage?.hasSuffix(".jpg") == true || listChatData2?.quoteMessage?.hasSuffix(".png") == true {
                replyLbl.text = "\u{2B12} Photo"
                replyImgVw.isHidden = false
                replyImgVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(listChatData2?.quoteMessage ?? ""))
            } else if listChatData2?.quoteMessage?.hasSuffix(".pdf") == true {
                replyLbl.text = "📄 PDF"
                replyImgVw.isHidden = true
            } else if listChatData2?.quoteMessage?.hasSuffix(".mp3") == true{
                replyLbl.text = "\u{266A} Audio"
                replyImgVw.isHidden = true
            } else if listChatData2?.quoteMessage?.hasSuffix(".mp4") == true{
               replyLbl.text = "\u{25B6} Video"
               replyImgVw.isHidden = false
                replyImgVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(listChatData2?.thumbnail ?? ""))
           } else {
                replyImgVw.isHidden = true
                replyLbl.text = listChatData2?.quoteMessage ?? ""
            }
            
            configureExpand(label: replyMsgLbl, text: listChatData2?.message ?? "", isExpanded: listChatData2?.isExpanded ?? false)
            
            
        }
    }
    
}

