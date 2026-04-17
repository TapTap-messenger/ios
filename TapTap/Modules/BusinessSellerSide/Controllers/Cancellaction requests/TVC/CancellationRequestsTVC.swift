//
//  CancellationRequestsTVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class CancellationRequestsTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblStatus: UILabel!
    @IBOutlet weak var lblOderNumber: UILabel!
    @IBOutlet weak var INVOICEnuMBER: UILabel!
    @IBOutlet weak var lblInvoiceName: UILabel!
    @IBOutlet weak var lblReason: UILabel!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
