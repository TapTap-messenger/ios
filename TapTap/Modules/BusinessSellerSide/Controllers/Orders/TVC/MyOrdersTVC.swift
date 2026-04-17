//
//  MyOrdersTVC.swift
//  TapTap
//
//  Created by cql213 on 11/04/24.
//

import UIKit

class MyOrdersTVC: UITableViewCell {
    
    @IBOutlet weak var lblOrderNumber: UILabel!
    @IBOutlet weak var productImage: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var statuslbl: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var buttonReviewBGview: CustomView!
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
