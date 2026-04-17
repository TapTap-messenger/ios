//
//  TabStoreProductListingCVC.swift
//  TapTap
//
//  Created by cql136 on 04/08/22.
//

import UIKit

class TabStoreProductListingCVC: UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productImg: UIImageView!
    @IBOutlet weak var productNameLbl: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var btnWishLis: UIButton!
    @IBOutlet weak var viewCut: UIView!
    @IBOutlet weak var lblMrpMax: UILabel!
    @IBOutlet weak var lblRed: UILabel!
    @IBOutlet weak var lblVolumeDisEndDate: UILabel!
    @IBOutlet weak var lblpercentage: UILabel!
    
    //MARK: - VARIABLES
    var callBackWishList : (()->())?
    
    @IBAction func btnWishListAction(_ sender: UIButton) {
        callBackWishList?()
    }
}
