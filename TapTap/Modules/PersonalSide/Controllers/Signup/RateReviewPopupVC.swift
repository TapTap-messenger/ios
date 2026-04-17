//
//  RateReviewPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/01/24.
//

import UIKit
import Cosmos

class RateReviewPopupVC: UIViewController {
    @IBOutlet weak var cosmosVw: CosmosView!
    @IBOutlet weak var txtVw: UITextView!
    var ratingCallBack : ((Int,String)->())?
    override func viewDidLoad() {
        super.viewDidLoad()
        txtVw.layer.borderColor = UIColor.lightGray.cgColor
        txtVw.layer.borderWidth = 1
    }
    
    @IBAction func btnCross(_ sender: UIButton){
        self.dismiss(animated: true)
    }
    
    @IBAction func btnSubmitReview(_ sender: UIButton){
        if txtVw.text.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyReview.rawValue, comment: ""))
        }else {
            self.dismiss(animated: true){
                self.ratingCallBack?(Int(self.cosmosVw.rating),(self.txtVw.text.trimmingCharacters(in: .whitespaces)))
            }
        }
    }

}
