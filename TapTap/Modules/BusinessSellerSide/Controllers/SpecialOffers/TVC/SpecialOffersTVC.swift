//
//  SpecialOffersTVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit

class SpecialOffersTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var productName: UILabel!
    @IBOutlet weak var originalPriceLbl: UILabel!
    @IBOutlet weak var startDateLbl: UILabel!
    @IBOutlet weak var btnEdit: UIButton!
    @IBOutlet weak var endDateLbl: UILabel!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var specialOfferLbl: UILabel!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var productImage: UIImageView!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
