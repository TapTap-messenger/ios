//
//  SignUpVC.swift
//  TapTap
//
//  Created by cql199 on 21/07/22.
//

import UIKit
import SafariServices

class SignUpVC: UIViewController ,UITextFieldDelegate, SFSafariViewControllerDelegate{
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        dismiss(animated: true)
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var userNameTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var passwordTF: UITextField!
    @IBOutlet weak var btnBackIcon: UIButton!
    @IBOutlet weak var btnSignUP: UIButton!
    @IBOutlet weak var btnCheckBox: UIButton!
    @IBOutlet weak var userNameAlertLabel: UILabel!
    @IBOutlet weak var userNameTFVw: UIView!
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    var isTermAccept = false
    var isUserNameAvailable = true
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        imgVw.contentMode = .scaleAspectFill
        btnSignUP.addTextShadow()
        userNameTF.delegate = self
    }
    
    //MARK:  - ACTION
    @IBAction func checkBoxBtn(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        isTermAccept.toggle()
    }
    
    @IBAction func btnTermCondition(_ sender: UIButton) {
        guard let url = URL(string: "https://taptap.chat/pages/terms_conditions.html"), UIApplication.shared.canOpenURL(url) else {
            return
        }
        let vc = SFSafariViewController(url: url)
        vc.delegate = self
        vc.modalPresentationStyle = .pageSheet
        self.present(vc, animated: true)
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnCamera(_ sender : UIButton) {
        self.view.endEditing(true)
        imagePickerClass(false, false, true).showPicker(self) { image, type, url, mediaType,duration in
            self.imgVw.image = image
        }
    }
    
    @IBAction func btnSignUp(_ sender: Any) {
        self.signupApi()
    }
 
    
    
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        switch textField {
        case userNameTF:
            if let text = textField.text,
               let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange,with: string)
                let trimmedString = updatedText.trimmingCharacters(in: .whitespaces)
                if !trimmedString.isEmpty {
                    self.viewModel.checkUserName(username: trimmedString) { isAvailable in
                        if isAvailable == false {
                            self.userNameAlertLabel.isHidden = false
                            self.userNameTFVw.layer.borderColor = AppColors.chatDeleteColor.value.cgColor
                            self.userNameTFVw.layer.borderWidth = 1
                            self.isUserNameAvailable = false
                        } else {
                            self.userNameTFVw.layer.borderColor = AppColors.appColor.value.cgColor
                            self.userNameTFVw.layer.borderWidth = 1
                            self.userNameAlertLabel.isHidden = true
                            self.isUserNameAvailable = true
                        }
                    }
                } else {
                    self.userNameTFVw.layer.borderColor = AppColors.appColor.value.cgColor
                    self.userNameTFVw.layer.borderWidth = 1
                    self.userNameAlertLabel.isHidden = true
                    self.isUserNameAvailable = true
                }
            }
            return range.location < 25
        default:
            return true
        }
    }
}

//MARK: - API'S
extension SignUpVC {
    private func signupApi() {
        if self.isUserNameAvailable == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.notAvailbleName.rawValue, comment: "") )
            return
        }
        viewModel.signupApi(username: userNameTF.text ?? "", profileImage: imgVw.image ?? UIImage(), email: emailTF.text ?? "", password: passwordTF.text ?? "", confirmPassword: passwordTF.text ?? "", isTermAccepted: isTermAccept) { data in
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "VerificationVC") as! VerificationVC
            vc.otpType = "2"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
