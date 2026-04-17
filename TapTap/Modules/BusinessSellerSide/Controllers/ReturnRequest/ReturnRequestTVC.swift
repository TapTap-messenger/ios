//
//  ReturnRequestTVC.swift
//  TapTap
//
//  Created by cql199 on 16/08/22.
//

import UIKit

class ReturnRequestTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var orderNoLbl: UILabel!
    @IBOutlet weak var invoiceNoLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var reasonLbl: UILabel!
    @IBOutlet weak var btnAccept: UIButton!
    @IBOutlet weak var btnReject: UIButton!
    @IBOutlet weak var statusLbl: UILabel!
    
    var listing : OrderListingModelBody?{
        didSet {
            btnAccept.isHidden = listing?.status == 0 ? false : true
            btnReject.isHidden = listing?.status == 0 ? false : true
            statusLbl.text = listing?.status == 1 ? NSLocalizedString("Approved",comment: "") : listing?.status == 2 ?  NSLocalizedString("Rejected",comment: "") : ""
            orderNoLbl.text = "Order Number: \(listing?.orderNo ?? "")"
            invoiceNoLbl.text = listing?.orderNo ?? ""
            dateLbl.text = "\(getDateFromTimeStamp(timeInterval: Double(listing?.created ?? 0)))"
            reasonLbl.text = listing?.reason ?? ""
        }
    }
    
    
    
   

}
