//
//  LeaveGroupPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/07/25.
//

import UIKit

class LeaveGroupPopupVC: UIViewController {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var btnYes: UIButton!
    @IBOutlet weak var btnNo: UIButton!
    
    var callBack: (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
