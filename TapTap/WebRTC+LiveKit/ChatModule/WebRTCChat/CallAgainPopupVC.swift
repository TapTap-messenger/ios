//
//  CallAgainPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 26/03/26.
//

import UIKit

class CallAgainPopupVC: UIViewController {
    
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var callBtn: UIButton!
    @IBOutlet weak var bgView: UIView!
    
    var calleName = String()
    var callData = String()
    var callback: ((LiveKitCallMode) -> Void)?
    var callType: LiveKitCallMode = .audio
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupData()
    }
    
    private func setupData() {
        bgView.layer.cornerRadius = 32
        bgView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        userNameLbl.text = calleName
        guard let data = callData.data(using: .utf8),
              let callLog = try? JSONDecoder().decode(CallLog.self, from: data) else {
            print(" CALL_LOG_UI JSON parse failed")
            return
        }
        
        let callType = callLog.call_type
        let iconName = callType == "video" ? "video.fill" : "phone.fill"
        self.callType = callType == "video" ? .video : .audio
        callBtn.setImage(UIImage(systemName: iconName), for: .normal)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if self.view == touches.first?.view {
            self.dismiss(animated: true)
        }
    }
    
    @IBAction func btnDismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnCallStart(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.callback?(self.callType)
        }
    }

}
