//
//  SaleReportTVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class SaleReportTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblTotalEarning: UILabel!
    @IBOutlet weak var cancelledOrdersLbl: UILabel!
    @IBOutlet weak var lblTotalOrders: UILabel!
    @IBOutlet weak var lblReturendOrders: UILabel!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()

    }
}
