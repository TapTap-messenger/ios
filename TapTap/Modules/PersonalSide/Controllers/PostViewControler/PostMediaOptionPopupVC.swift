//
//  PostMediaOptionPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 19/11/24.
//

import UIKit

class PostMediaOptionPopupVC: UIViewController {
    @IBOutlet weak var titleLbl:  UILabel!
    @IBOutlet weak var btnFirst: UIButton!
    @IBOutlet weak var btnSecond: UIButton!
    
    var optionCallBack: ((String)->())?
    override func viewDidLoad() {
        super.viewDidLoad()
        if accessibilityHint == "selectSource" {
            titleLbl.text = NSLocalizedString("SELECT SOURCE", comment: "")
            btnFirst.setTitle(NSLocalizedString("CAMERA", comment: ""), for: .normal)
            btnSecond.setTitle(NSLocalizedString("GALLERY", comment: ""), for: .normal)
        } else {
            titleLbl.text = NSLocalizedString("CHOOSE THE OPTION", comment: "")
            btnFirst.setTitle(NSLocalizedString("VIDEO", comment: ""), for: .normal)
            btnSecond.setTitle(NSLocalizedString("PHOTO", comment: ""), for: .normal)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    @IBAction func btnFirstAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.optionCallBack?(self.accessibilityHint == "selectSource" ? "CAMERA" : "VIDEO" )
        }
    }
    
    @IBAction func btnSecondAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.optionCallBack?(self.accessibilityHint == "selectSource" ? "GALLERY" : "PHOTO" )
        }
    }
    
    @IBAction func btnCancelAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}
