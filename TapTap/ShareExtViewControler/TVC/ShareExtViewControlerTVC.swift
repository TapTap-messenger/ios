//
//  ShareExtViewControlerTVC.swift
//  TapTap
//
//  Created by cqlm2 on 15/12/25.
//

import UIKit

class ShareExtViewControlerTVC: UITableViewCell {

    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var lastMsgLbl: UILabel!
    @IBOutlet weak var btnSend: UIButton!
    
    
    var messageListing: UserEntity? {
        didSet {
            userNameLbl.text = messageListing?.name ?? appName
            userImgVw.imageLoad2(imageUrl: messageListing?.profileImage ?? "")
            lastMsgLbl.text = messageListing?.lastMessage ?? ""
        }
    }
    
    
}
