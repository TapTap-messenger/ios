//
//  BackupMnemonicPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/06/25.
//

import UIKit

class BackupMnemonicPopupVC: UIViewController {
    var callBack: (()->())?
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnCancel(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnContinue(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.callBack?()
        }
    }
    

}
