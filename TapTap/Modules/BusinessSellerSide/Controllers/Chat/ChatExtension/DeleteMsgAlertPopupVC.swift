//
//  DeleteMsgAlertPopupVC.swift
//  TapTap
//
//  Created by cql213 on 15/04/24.
//

import UIKit

class DeleteMsgAlertPopupVC: UIViewController {
    
    var callBack:((_ deleteType: Int)->())?
    var senderID : Int?
    
    @IBOutlet weak var forAllBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        forAllBtn.isHidden = senderID == Store.userDetails?.id ? false : true
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard let touch = touches.first else { return }
        if touch != self.view {
            self.dismiss(animated: true)
        }
    }
    

    @IBAction func didTapDeleteForBoth(_ sender: Any) {
        self.dismiss(animated: true) {
            self.callBack?(2)
        }
        
    }
    
    @IBAction func didTapDeleteForMe(_ sender: Any) {
        self.dismiss(animated: true) {
            self.callBack?(1)
        }
    }
    
}
