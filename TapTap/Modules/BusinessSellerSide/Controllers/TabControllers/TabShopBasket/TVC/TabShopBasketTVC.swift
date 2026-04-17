//
//  TabShopBasketTVC.swift
//  TapTap
//
//  Created by cql136 on 04/08/22.
//

import UIKit

class TabShopBasketTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var btnAdd: UIButton!
    @IBOutlet weak var btnSub: UIButton!
    @IBOutlet weak var lblCount: UILabel!
    @IBOutlet weak var productPriceLbl: UILabel!
    @IBOutlet weak var productNameLbl: UILabel!
    @IBOutlet weak var productImg: UIImageView!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var backView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
