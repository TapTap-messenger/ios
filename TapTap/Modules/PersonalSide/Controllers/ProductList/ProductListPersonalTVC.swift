//
//  ProductListPersonalTVC.swift
//  TapTap
//
//  Created by cql199 on 18/08/22.
//

import UIKit

class ProductListPersonalTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var lblProductQty: UILabel!
    @IBOutlet weak var lblProductPrice: UILabel!
    @IBOutlet weak var lblProductName: UILabel!
    @IBOutlet weak var imageProduct: UIImageView!
    @IBOutlet weak var lblProductType: UILabel!
    @IBOutlet weak var statusVw: UIView!
    @IBOutlet weak var statusLbl: UILabel!
    @IBOutlet weak var lblBrandName: UILabel!
    @IBOutlet weak var cancelVw: UIView!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var lblOption: UILabel!
    @IBOutlet weak var btnStatus: UIButton!
    @IBOutlet weak var btnEscrowTime: UIButton!
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
