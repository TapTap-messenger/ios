//
//  PaymentSuccessPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 16/01/24.
//

import UIKit

class PaymentSuccessPopupVC: UIViewController {
    var callBack: (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        
    }
    

    @IBAction func btnOk(_ sender : UIButton){
        self.dismiss(animated: true){
            self.callBack?()
        }
    }

}
