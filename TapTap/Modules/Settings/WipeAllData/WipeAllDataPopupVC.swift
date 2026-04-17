//
//  WipeAllDataPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/02/26.
//

import UIKit

class WipeAllDataPopupVC: UIViewController {

    var callBack: (() -> Void)?
    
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
