//
//  WishListPersonalTVC.swift
//  TapTap
//
//  Created by cql199 on 10/08/22.
//

import UIKit

class WishListPersonalTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productNumberLbl: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblBrandName: UILabel!
    @IBOutlet weak var btnLike: UIButton!
    //MARK: - VARIABLES
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}

class WishListPersonalShopTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var shopImage: UIImageView!
    @IBOutlet weak var lblShopName: UILabel!
    @IBOutlet weak var btnLike: UIButton!
    //MARK: - VARIABLES
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
