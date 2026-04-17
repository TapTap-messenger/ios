//
//  SendMsgReqPopUpVC.swift
//  TapTap
//
//  Created by cqlm2 on 08/07/24.
//

import UIKit

class SendMsgReqPopUpVC: UIViewController {
    var user2Id : Int?
    @IBOutlet weak var txtVw: UITextView!
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    @IBAction func btnCrossAction(_ sender: UIButton){
        self.dismiss(animated: true)
    }
    
    @IBAction func btnSendAction(_ sender: UIButton){
        if txtVw.text.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message:NSLocalizedString(RegexMessage.emptyMsg.rawValue, comment: ""))
        } else {
            self.dismiss(animated: true) {
                SocketIOManager.sharedInstance.send_message_emitter(user2Id:[String(self.user2Id ?? 0)], messageType: 5, message:  self.txtVw.text ?? "", isForword: 0, quoteMsgId: 0)
            }
        }
    }
    
    @IBAction func btnCancelAction(_ sender: UIButton){
        self.dismiss(animated: true)
    }
   

}
