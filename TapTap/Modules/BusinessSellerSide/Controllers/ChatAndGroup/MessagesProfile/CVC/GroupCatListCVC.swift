//
//  GroupCatListCVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/11/25.
//

import UIKit

class GroupCatListCVC: UICollectionViewCell {
    @IBOutlet weak var bgVw: UIView!
    @IBOutlet weak var catImgVw: UIImageView!
    @IBOutlet weak var catNameLbl: UILabel!
    @IBOutlet weak var catNameBgVw: UIView!
    
    override func awakeFromNib() {
        catNameBgVw.clipsToBounds = true
        catNameBgVw.layer.cornerRadius = 10
        catNameBgVw.layer.maskedCorners = [.layerMinXMaxYCorner,.layerMaxXMaxYCorner]
    }
    
}

