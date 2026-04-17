//
//  SalePersonCVCList.swift
//  TapTap
//
//  Created by cql136 on 24/08/22.
//

import UIKit

class SalePersonCVCList: UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var lblProductName: UILabel!
    @IBOutlet weak var lblProductPrice: UILabel!
    @IBOutlet weak var btnWishList: UIButton!
    @IBOutlet weak var backview: UIView!
    
    //MARK: - VARIABLES
    var callBack :(()->())?
    
    //MARK: - ACTINO
    @IBAction func btnLikeActino(_ sender: UIButton) {
        callBack?()
    }
}
