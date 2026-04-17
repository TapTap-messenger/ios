//
//  InviteUserTVC.swift
//  TapTap
//
//  Created by CQL on 07/08/23.
//

import UIKit

//SmimpleCell
class InviteUserTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var btnInvite: UIButton!
    @IBOutlet weak var lblNumber: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
}

//Header
class InviteUserHeaderTVC: UITableViewCell {

    //MARK: - OUTLES
    @IBOutlet weak var lblHeader: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
}
