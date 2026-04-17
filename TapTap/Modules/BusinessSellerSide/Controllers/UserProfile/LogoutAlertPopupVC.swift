//
//  LogoutAlertPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 23/07/25.
//

import UIKit

class LogoutAlertPopupVC: UIViewController {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var subTitleLbl: UILabel!
    var callBack: (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = self.accessibilityHint == "logout" ? NSLocalizedString("Sign out", comment: "") : NSLocalizedString("Delete account", comment: "")
        subTitleLbl.text = self.accessibilityHint == "logout" ? NSLocalizedString("Are you sure you want to sign out?", comment: "") : NSLocalizedString("Are you sure you want to delete your account?", comment: "")
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    @IBAction func btnYesAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.callBack?()
        }
    }
    
    @IBAction func btnNoAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }

}
