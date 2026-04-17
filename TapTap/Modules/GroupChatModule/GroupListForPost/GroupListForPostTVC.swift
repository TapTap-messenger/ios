//
//  GroupListForPostTVC.swift
//  TapTap
//
//  Created by cqlm2 on 21/01/26.
//

import UIKit

class GroupListForPostTVC: UITableViewCell {

    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupTypeImgVw: UIImageView!
    @IBOutlet weak var radioIcon: UIImageView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var groupDescriptionLbl: UILabel!
    
    
    var listing: GroupChatListBody? {
        didSet {
            groupImgVw.imageLoad3(imageUrl: listing?.groupImage ?? "")
            groupImgVw.layer.borderWidth = 1.5
            
            let borderColor = listing?.groupType == 1 ? AppColors.lightBlue.value : AppColors.yellowNew.value
            groupImgVw.layer.borderColor = borderColor.cgColor
            groupNameLbl.text = listing?.groupName ??  appName
            groupDescriptionLbl.text = listing?.description ?? ""
            groupTypeImgVw.image = listing?.groupType == 1 ? UIImage(named: "globeBlue") : UIImage(named: "Ellipse 464")

        }
    }
    
    
}
