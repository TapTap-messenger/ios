//
//  ProductInventoryTVC.swift
//  TapTap
//
//  Created by cql199 on 22/07/22.
//

import UIKit

class ProductInventoryTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var imageProduct: UIImageView!
    @IBOutlet weak var lblBrandName: UILabel!
    @IBOutlet weak var lblProductType: UILabel!
    @IBOutlet weak var lblQty: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var btnDelete : UIButton!
    @IBOutlet weak var btnEdit : UIButton!
    //MARK: - VARIABLES
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
}
