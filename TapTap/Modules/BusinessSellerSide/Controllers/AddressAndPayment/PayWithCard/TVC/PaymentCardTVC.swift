//
//  PaymentCardTVC.swift
//  TapTap
//
//  Created by cql136 on 05/08/22.
//

import UIKit

class PaymentCardTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var lblCardName: UILabel!
    @IBOutlet weak var btnRemove: UIButton!
    @IBOutlet weak var lblCardNumber: UILabel!
    @IBOutlet weak var cardImg: UIImageView!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    
    }
}
