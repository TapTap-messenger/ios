//
//  ChatReceiverTVC.swift
//  TapTap
//
//  Created by cql199 on 16/08/22.
//

import UIKit

class ChatReceiverTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var replyUserImgVw: UIImageView!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var btnTranslate: UIButton!
    @IBOutlet weak var lblMessage: UILabel!
    @IBOutlet weak var msgBGview: UIView!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var trailingContraints: NSLayoutConstraint!
    @IBOutlet weak var mediaIVM: UIImageView!
    @IBOutlet weak var editImgVw: UIImageView!
    @IBOutlet weak var replyLbl: UILabel!
    @IBOutlet weak var replyImgVw: UIImageView!
    @IBOutlet weak var replyMsgLbl: UILabel!
    @IBOutlet weak var replyTimeLbl: UILabel!
    @IBOutlet weak var msgReactionLbl: UILabel!
    @IBOutlet weak var msgReactionVw: UIView!
    @IBOutlet weak var replyMsgReactionLbl: UILabel!
    @IBOutlet weak var replyMsgReactionVw: UIView!
    
    //MARK: - VARIABLES
    var profileImgURL: String?
    
    
    var listChatDataLink : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            trailingContraints.constant = 16
            btnTranslate.isHidden =  true
            mediaIVM.isHidden = true
            userImgVw.imageLoad2(imageUrl: self.profileImgURL ?? "")
            editImgVw.isHidden = listChatDataLink?.msgType == 10 ? false : true
            let isoDate = Double(self.listChatDataLink?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDate.text = date.timeAgo()
            msgReactionVw.isHidden = (listChatDataLink?.reactions?.count == 0 || listChatDataLink?.reactions == nil) ? true : false
            msgReactionLbl.text = listChatDataLink?.reactions?.map({$0.reaction ?? ""}).joined()
            msgBGview.backgroundColor = AppColors.viewBGGrey.value
            let font = UIFont(name: "SpaceGrotesk-Light", size: 16)
            let underlineAttribute: [NSAttributedString.Key: Any] = [
                .underlineStyle: NSUnderlineStyle.thick.rawValue,
                .font: font as Any]
            let underlineAttributedString = NSAttributedString(string: listChatDataLink?.message ?? "", attributes: underlineAttribute)
            lblMessage.attributedText = underlineAttributedString
        }
    }
    
    var listChatData : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            trailingContraints.constant = 16
            btnTranslate.isHidden =  false
            mediaIVM.isHidden = true
            userImgVw.imageLoad2(imageUrl: self.profileImgURL ?? "")
            editImgVw.isHidden = listChatData?.msgType == 10 ? false : true
            let isoDate = Double(self.listChatData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDate.text = date.timeAgo()
            msgReactionVw.isHidden = (listChatData?.reactions?.count == 0 || listChatData?.reactions == nil) ? true : false
            msgReactionLbl.text = listChatData?.reactions?.map({$0.reaction ?? ""}).joined()
            btnTranslate.isHidden = listChatData?.message?.containsOnlyEmoji == true
            let font = listChatData?.message?.containsOnlyEmoji == true ? UIFont(name: "SpaceGrotesk-Light", size: 44) : UIFont(name: "SpaceGrotesk-Light", size: 16)
            lblMessage.font = font
            msgBGview.backgroundColor = listChatData?.message?.containsOnlyEmoji == true ? .clear : AppColors.viewBGGrey.value
            lblMessage.textColor = .white
            
            configureExpand(label: lblMessage, text: listChatData?.message ?? "", isExpanded: listChatData?.isExpanded ?? false)
        
        }
        
    }
    
    var listChatData1 : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            userImgVw.imageLoad2(imageUrl: self.profileImgURL ?? "")
            msgReactionVw.isHidden = (listChatData1?.reactions?.count == 0 || listChatData1?.reactions == nil) ? true : false
            msgReactionLbl.text = listChatData1?.reactions?.map({$0.reaction ?? ""}).joined()
            let isoDate = Double(self.listChatData1?.createdAt ?? 0)
            btnTranslate.isHidden = true
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDate.text = date.timeAgo()
            let font = UIFont(name: "SpaceGrotesk-Light", size: 16)
            lblMessage.font = font
            
            lblMessage.text = listChatData1?.message ?? ""
            mediaIVM.isHidden = false
            trailingContraints.constant = 40
            if listChatData1?.msgType == 2 {
                mediaIVM.image = UIImage(named:"ic_pdf")!
            } else {
                mediaIVM.image = UIImage(named:"ic_playbutton")!
            }
        }
    }
    
    
    var listChatData2 : GetMessageModelElement? {
        didSet {
            layoutIfNeeded()
            let isoDate = Double(self.listChatData2?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            replyTimeLbl.text = date.timeAgo()
            replyUserImgVw.imageLoad2(imageUrl: self.profileImgURL ?? "")
            
            replyMsgReactionVw.isHidden = (listChatData2?.reactions?.count == 0 || listChatData2?.reactions == nil) ? true : false
            replyMsgReactionLbl.text = listChatData2?.reactions?.map({$0.reaction ?? ""}).joined()
            if listChatData2?.quoteMessage?.hasSuffix(".jpeg") == true || listChatData2?.quoteMessage?.hasSuffix(".jpg") == true || listChatData2?.quoteMessage?.hasSuffix(".png") == true {
                replyLbl.text = "\u{2B12} Photo"
                replyImgVw.isHidden = false
                replyImgVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(listChatData2?.quoteMessage ?? ""))
            } else if listChatData2?.quoteMessage?.hasSuffix(".pdf") == true {
                replyLbl.text = "📄 PDF"
                replyImgVw.isHidden = true
            } else if listChatData2?.quoteMessage?.hasSuffix(".mp3") == true {
                replyLbl.text = "\u{266A} Audio"
                replyImgVw.isHidden = true
            } else if listChatData2?.quoteMessage?.hasSuffix(".mp4") == true {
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

