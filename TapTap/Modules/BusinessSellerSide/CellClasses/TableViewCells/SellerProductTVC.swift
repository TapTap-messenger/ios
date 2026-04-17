//
//  SellerProductTVC.swift
//  TapTap
//
//  Created by cql199 on 22/07/22.
//

import UIKit

class SellerProductTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var imageProduct: UIImageView!
    @IBOutlet weak var lblBrandName: UILabel!
    @IBOutlet weak var lblProductType: UILabel!
    @IBOutlet weak var lblQty: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

}
