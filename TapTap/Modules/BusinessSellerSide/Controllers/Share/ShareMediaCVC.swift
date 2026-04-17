//
//  ShareMediaCVC.swift
//  TapTap
//
//  Created by cqlm2 on 04/02/25.
//

import UIKit

class ShareMediaCVC: UICollectionViewCell {
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var userImgVw: UIImageView!
    
    var listData: UserEntity? {
        didSet {
            userImgVw.imageLoad2(imageUrl: listData?.profileImage ?? "")
            userNameLbl.text = listData?.name ?? appName
        }
    }
    
}
