//
//  VolumeDiscountTVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class VolumeDiscountTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblMinOrderQuantity: UILabel!
    @IBOutlet weak var lblMinOrderQuantityAns: UILabel!
    @IBOutlet weak var lblDiscount: UILabel!
    @IBOutlet weak var lblDiscountAns: UILabel!
    @IBOutlet weak var lblStartDate: UILabel!
    @IBOutlet weak var lblEndDateAns: UILabel!
    @IBOutlet weak var lblEndDate: UILabel!
    @IBOutlet weak var lblStartDateAns: UILabel!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var btnEdit: UIButton!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
