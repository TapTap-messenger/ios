//
//  DeleteGroupPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 29/01/26.
//

import UIKit

class DeleteGroupPopupVC: UIViewController {
    
    var callBack: (() -> Void)?
    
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
