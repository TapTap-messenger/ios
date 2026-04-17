//
//  OffersPersonalTVC.swift
//  TapTap
//
//  Created by cql199 on 18/08/22.
//

import UIKit

class OffersPersonalTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblCurrentPrice: UILabel!
    @IBOutlet weak var lblDisscount: UILabel!
    @IBOutlet weak var lblVolumeDis: UILabel!
    
    //MARK:  - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
}
