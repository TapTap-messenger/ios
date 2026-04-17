//
//  imageVC.swift
//  TapTap
//
//  Created by CQL on 10/10/23.
//

import UIKit
import IQKeyboardManagerSwift
class imageVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var userNameLable: UILabel!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var commentVw: UIView!
    //MARK: - VARIABLES
    var imageData = String()
    var userName : String?
    var userProfileImage : String?
    var user2ID = String()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        commentVw.isHidden = user2ID == Store.userDetails?.id?.description ? true : false
        setup()
        keyboardHandling()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        img.imageLoad2(imageUrl: imageData)
        //translateText(text: userName ?? "", lbl: userNameLable)
       userNameLable.text = userName
        userImage.imageLoad2(imageUrl: userProfileImage ?? "")
        userImage.isUserInteractionEnabled = true
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(btnProfileTapped(_:)))
        userImage.addGestureRecognizer(gesture)
    }
    
    @objc func btnProfileTapped(_ sender: UITapGestureRecognizer) {
       
        let stry = UIStoryboard(name: "Main", bundle: nil)
        let vc = stry.instantiateViewController(identifier: "ProfileInfoVC") as! ProfileInfoVC
        vc.hidesBottomBarWhenPushed = true
        vc.profileID = Int(user2ID) ?? 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK: - ACTION
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
        
    }
    
    @IBAction func btnSendComment(_ sender: UIButton) {
        if textField.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message:NSLocalizedString(RegexMessage.emptyMsg.rawValue, comment: ""))
        } else {
            SocketIOManager.sharedInstance.send_message_emitter(user2Id:[self.user2ID], messageType: 5, message:  textField.text?.trimmingCharacters(in: .whitespaces) ?? "", isForword: 0, quoteMsgId: 0)
            textField.resignFirstResponder()
            CommonUtilities.shared.showToast(message: RegexMessage.msgSendSuccess.rawValue)
            textField.text = ""
        }
    }
    
   
    
}
extension imageVC {
    
     func keyboardHandling(){
         IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(imageVC.self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        self.bottomConstraint.constant = 0
    }
    
    @objc func keyboardWillShow(notification: NSNotification){
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            if UIDevice().userInterfaceIdiom == .phone {
               
                switch UIScreen.main.nativeBounds.height {
                case 1136,1334,1920, 2208:
                    self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom + 3)
                case 2436,2688,1792:
                    self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom + 6)
                default:
                    self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom + 6)
                }
            }
            self.view.layoutIfNeeded()
            self.view.setNeedsLayout()
        }
    }
    
    
}
extension imageVC {
    private func translateText(text: String, lbl: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    lbl.text = translatedText
                }else {
                    lbl.text = text
                }
            }
        }
    }
}
