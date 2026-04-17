//
//  ReasonForReturnVC.swift
//  TapTap
//
//  Created by cql136 on 06/09/22.
//

import UIKit

class ReasonForReturnVC: UIViewController {
    
    //MARK: - LIFE CYCLE
    @IBOutlet weak var txtVw: UITextView!
    @IBOutlet weak var titleTxtLbl: UILabel!
    var isFromCancel = false
    var callBack:((String)->())?
    override func viewDidLoad() {
        super.viewDidLoad()
        translateText(text: isFromCancel == true ? "Reason for cancel" : "Reason for return", lable: titleTxtLbl)
    //    titleTxtLbl.text = isFromCancel == true ? "Reason for cancel" : "Reason for return"
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnExit(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func btnOk(_ sender: Any) {
        
       if self.txtVw.text.trimmingCharacters(in: .whitespaces).isEmpty == true {
           CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyReason.rawValue, comment: ""))
        }else {
            self.dismiss(animated: false){
                self.callBack?(self.txtVw.text.trimmingCharacters(in: .whitespaces))
            }
        }
        
    }
}
extension ReasonForReturnVC {
    private func translateText(text: String,lable: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    lable.text = translatedText
                } else {
                    lable.text = text
                }
            }
        }
    }
}
