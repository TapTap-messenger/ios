//
//  ShowProductsTVC.swift
//  TapTap
//
//  Created by cql136 on 01/09/22.
//

import UIKit

class ShowProductsTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var lblBrandName: UILabel!
    @IBOutlet weak var lblProductName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblQty: UILabel!
    @IBOutlet weak var lblProductType: UILabel!
    @IBOutlet weak var btnReturn: UIButton!
    @IBOutlet weak var btnAddRating: UIButton!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var lblDeliveredBy: UILabel!
    
    //MARK: - VIEW LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }

}
