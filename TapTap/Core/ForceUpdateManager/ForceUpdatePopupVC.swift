//
//  ForceUpdatePopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/01/25.
//

import UIKit

class ForceUpdatePopupVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    var callBack: (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = "A new version of the app (\(accessibilityHint ?? "")) is available. Please update for better experience."
    }

    @IBAction func btnUpdate(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.callBack?()
        }
    }
    
}
