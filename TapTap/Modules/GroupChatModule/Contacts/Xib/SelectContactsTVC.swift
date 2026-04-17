//
//  SelectContactsTVC.swift
//  TapTap
//
//  Created by GauravDhiman on 17/07/25.
//

import UIKit

class SelectContactsTVC: UITableViewCell {
    
    //MARK: - Outlets
    @IBOutlet weak var contactImage: UIImageView!
    @IBOutlet weak var selcetedCircleImage: UIImageView!
    @IBOutlet weak var contactNameLabel: UILabel!
    @IBOutlet weak var contactCaptionLabel: UILabel!
    @IBOutlet weak var adminLabel: UILabel!
    @IBOutlet weak var removeBtn: UIButton!
    
    var listing: FriendListModelBody? {
        didSet {
            contactNameLabel.text = listing?.userName ?? ""
            contactCaptionLabel.text = listing?.userBio ?? ""
            contactImage.imageLoad3(imageUrl: listing?.userImage ?? "")
        }
    }
    
    
    func configure(with member: GroupMember, isCurrentUserAdmin: Bool) {
           
           contactNameLabel.text = member.username ?? ""
           contactCaptionLabel.text = member.userbio ?? ""
           contactImage.imageLoad3(imageUrl: member.userImage ?? "")
           adminLabel.isHidden = member.isAdmin != 1
           
           let isSameUser = member.userID == Store.userDetails?.id
           removeBtn.isHidden = !(isCurrentUserAdmin && !isSameUser)
       }
    
    
}


class SelectContactsCVC: UICollectionViewCell {
    
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    
    var listing: FriendListModelBody? {
        didSet {
            userNameLbl.text = listing?.userName ?? ""
            userImgVw.imageLoad3(imageUrl: listing?.userImage ?? "")
        }
    }
    
}
