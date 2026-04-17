//
//  SwapAlertPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 19/03/25.
//

import UIKit

class SwapAlertPopupVC: UIViewController {
    
    @IBOutlet weak var dismissBtn: UIButton!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var btnContinue: UIButton!
    @IBOutlet weak var msgLbl: UILabel!
    
    var count = 5
    var dismissTimer = Timer()
    var callBack: ((Bool)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.dismissTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.update), userInfo: nil, repeats: true)
        let msg = NSLocalizedString("“Note: To complete your IGSC purchase, you will first buy BNB. Immediately after, the app will provide you to convert that BNB to IGSC.”", comment: "")
        self.msgLbl.text = msg
        
    }
    
    @objc func update() {
        if (count > 0) {
            count = count - 1
            dismissBtn.setTitle((count.description), for: .normal)
        } else {
            dismissBtn.isHidden = true
            btnCancel.isEnabled = true
            btnContinue.isEnabled = true
        }
    }
    
    
    @IBAction func btnCancelAction(_ sender: UIButton){
        self.dismiss(animated: true) {
            self.callBack?(false)
        }
    }
    
    @IBAction func btnContinue(_ sender: UIButton){
        self.dismiss(animated: true) {
            self.callBack?(true)
        }
    }
    
    
}
