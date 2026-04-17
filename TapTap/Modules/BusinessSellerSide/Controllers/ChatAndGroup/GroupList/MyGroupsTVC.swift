//
//  MyGroupsTVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/07/25.
//

import UIKit

class MyGroupsTVC: UITableViewCell {

    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var lastMsgLbl: UILabel!
    @IBOutlet weak var unreadCountLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var memberCountLbl: UILabel!
    @IBOutlet weak var unreadCountVw: UIView!
    @IBOutlet weak var silentVw: UIView!
    @IBOutlet weak var pinVw: UIView!
    @IBOutlet weak var lockIcon: UIImageView!
    @IBOutlet weak var btnJoin: UIButton!
    
    var listing: GroupChatListBody? {
        didSet {
            groupImgVw.imageLoad3(imageUrl: listing?.groupImage ?? "")
            groupImgVw.layer.borderWidth = 1.5
            btnJoin.isHidden = listing?.isJoin == 1
            let borderColor = listing?.groupType == 1 ? AppColors.lightBlue.value : AppColors.yellowNew.value
            groupImgVw.layer.borderColor = borderColor.cgColor
            groupNameLbl.text = listing?.groupName ??  appName
            lastMsgLbl.text = listing?.description ?? NSLocalizedString("Start chat", comment: "")
            lockIcon.image = listing?.groupType == 1 ? UIImage(named: "globeBlue") : UIImage(named: "Ellipse 464")
            let memberCount = "\(NSLocalizedString("Member", comment: "")) \(listing?.memberCount ?? 0)"
            memberCountLbl.text = listing?.isJoin == 0 ? memberCount : ""
            if let lastMessageTime = self.listing?.lastMessageTime, lastMessageTime != 0 {
                let isoDate = Double(lastMessageTime)
                let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
                timeLbl.text = listing?.isJoin == 1 ? date.timeAgo() : ""
            } else {
                timeLbl.text = ""
            }
        }
    }
}
