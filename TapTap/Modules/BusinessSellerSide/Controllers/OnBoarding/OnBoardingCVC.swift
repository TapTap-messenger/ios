//
//  OnBoardingCVC.swift
//  TapTap
//
//  Created by cqlm2 on 08/07/25.
//

import UIKit

class OnBoardingCVC: UICollectionViewCell {
    
    @IBOutlet weak var bgVw: UIView!
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var descLbl: UILabel!
    
    override  func awakeFromNib() {
        bgVw.clipsToBounds = true
        bgVw.layer.cornerRadius = 40
        bgVw.layer.maskedCorners = [.layerMinXMinYCorner,.layerMaxXMinYCorner]
    }
    
}
