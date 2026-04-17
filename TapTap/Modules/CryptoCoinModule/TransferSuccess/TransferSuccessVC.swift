//
//  TransferSuccessVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit

class TransferSuccessVC: UIViewController {
    @IBOutlet weak var amountLbl: UILabel!
    @IBOutlet weak var nameLbl: UILabel!
   
    var amount: String?
    var sendTo: String?
    override func viewDidLoad() {
        super.viewDidLoad()
        amountLbl.text = "\(NSLocalizedString("You have successfully sent", comment: "")) \(amount ?? "")"
        
        if let sendTo = self.sendTo, sendTo != "" {
            nameLbl.text = "To \n\(sendTo)"
        }
    }
    

    @IBAction func btnDoneAction(_ sender: UIButton) {
        self.navigationController?.popToRootViewController(animated: true)
    }
    
}
