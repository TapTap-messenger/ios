//
//  DeliveryOptionTVC.swift
//  TapTap
//
//  Created by CQL on 29/08/23.
//

import UIKit

class DeliveryOptionTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var btn: UIButton!
    @IBOutlet weak var lblName: UILabel!
    
    //MARK: - VARIABLES
    var callBackBtn : (()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    //MARK: - ACTION
    @IBAction func btnAction(_ sender: UIButton) {
        callBackBtn?()
    }
}
