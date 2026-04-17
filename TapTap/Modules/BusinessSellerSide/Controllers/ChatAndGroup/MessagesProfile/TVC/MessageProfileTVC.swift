//
//  MessageProfileTVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit

class MessageProfileTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var messageTextLbl: UILabel!
    @IBOutlet weak var profileNameLbl: UILabel!
    @IBOutlet weak var greenOnlineIndicatorView: UIView!
    @IBOutlet weak var profileImg: UIImageView!
    @IBOutlet weak var ImgTick: UIImageView!
    @IBOutlet weak var ImgLock: UIImageView!
    @IBOutlet weak var msgCountVw: UIView!
    @IBOutlet weak var msgCountLbl: UILabel!
    @IBOutlet weak var muteVw: UIView!
    @IBOutlet weak var pinVw: UIView!
    @IBOutlet weak var muteIconImg: UIImageView!
    @IBOutlet weak var msgCountBgMainVw: UIView!
    @IBOutlet weak var eyeSeenImg: UIImageView!
    
    var messageListing: UserEntity? {
        didSet {
            
            profileImg.layer.borderWidth = 1
            profileImg.layer.borderColor = AppColors.chatPinColor.value.cgColor
            
            let isoDate = Double(self.messageListing?.lastMessageDate ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            timeLbl.text = date.timeAgo()
            
            eyeSeenImg.isHidden = true
            profileNameLbl.text = messageListing?.name ?? appName
            msgCountVw.isHidden = true
            profileImg.imageLoad2(imageUrl: messageListing?.profileImage ?? "")
            pinVw.isHidden = messageListing?.isPinned == 0 ? true : false
            muteVw.isHidden = true
            msgCountLbl.text = "0"
            messageTextLbl.text = messageListing?.lastMessage ?? "Tap to chat"
        }
    }
}

