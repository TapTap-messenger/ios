//
//  AnonymouslySetupVC.swift
//  TapTap
//
//  Created by cqlm2 on 22/07/24.
//

import UIKit

class AnonymouslySetupVC: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var profileImgVw: UIImageView!
    @IBOutlet weak var nameTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var userNameAlertLabel: UILabel!
    @IBOutlet weak var userNameTFVw: UIView!
    
    private var isUserNameAvailable = true
    var viewModel = AuthViewModel()
    var updatePhoto = false
    override func viewDidLoad() {
        super.viewDidLoad()
        nameTF.delegate = self
    }
    
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        switch textField {
        case nameTF :
            
            if let text = textField.text,
               let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange,with: string)
                let trimmedString = updatedText.trimmingCharacters(in: .whitespaces)
                if !trimmedString.isEmpty {
                    self.viewModel.checkUserName(username: trimmedString) { [weak self] isAvailable in
                        guard let self = self else { return }
                        if isAvailable == false {
                            self.userNameAlertLabel.isHidden = false
                            self.userNameTFVw.layer.borderColor = AppColors.chatDeleteColor.value.cgColor
                            self.userNameTFVw.layer.borderWidth = 1
                            self.isUserNameAvailable = false
                        } else {
                            self.userNameTFVw.layer.borderColor = UIColor.clear.cgColor
                            self.userNameTFVw.layer.borderWidth = 0
                            self.userNameAlertLabel.isHidden = true
                            self.isUserNameAvailable = true
                        }
                    }
                } else {
                    self.userNameTFVw.layer.borderColor = UIColor.clear.cgColor
                    self.userNameTFVw.layer.borderWidth = 0
                    self.userNameAlertLabel.isHidden = true
                    self.isUserNameAvailable = true
                }
            }
            
            return range.location < 25
        default:
            return true
        }
    }
    
    @IBAction func btnOpenCamera(_ sender: UIButton) {
        self.view.endEditing(true)
        imagePickerClass(false, false, true).showPicker(self) { [weak self] image, type, url, mediaType,duration in
            guard let self = self else { return }
            self.profileImgVw.image = image
            self.updatePhoto = true
        }
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func getCodeAction(_ sender: UIButton) {
        if self.isUserNameAvailable == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.notAvailbleName.rawValue, comment: "") )
            return
        }
        
        if validateAnonymouslySignUp(image: self.profileImgVw, name: nameTF.text ?? "", email: emailTF.text ?? "") {
            self.viewModel.editProfileApi(name: nameTF.text ?? "",updatePhoto: self.updatePhoto, image: self.profileImgVw.image ?? UIImage(), bio: "", email: emailTF.text ?? "", phone: "") { [weak self] response in
                guard let self = self else { return }
                Store.userDetails?.email = self.emailTF.text ?? ""
                Store.userDetails?.image = userImageURL + (response?.image ?? "")
                Store.userDetails?.username = nameTF.text ?? ""
                Store.userDetails?.name = nameTF.text ?? ""
                Store.autoLogin = true
                
                let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = storyBoard.instantiateViewController(identifier: String(describing: AnonymouslyQRPopupVC.self)) as? AnonymouslyQRPopupVC else { return }
                vc.callBack = { [weak self] in
                    self?.goToTabBar()
                }
                vc.modalPresentationStyle = .overFullScreen
                vc.modalTransitionStyle = .crossDissolve
                self.present(vc, animated: true)

            }
        }
    }
}
extension AnonymouslySetupVC {
    
    @MainActor
    private func goToTabBar() {
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        redViewController.selectedIndex = 1
        explorePopup = Store.userDetails?.role == 1 ? false : true
        let nav = UINavigationController.init(rootViewController: redViewController)
        nav.isNavigationBarHidden = true
        let transition = CATransition()
        transition.duration = 0.5
        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        transition.type = CATransitionType.push
        transition.subtype = CATransitionSubtype.fromTop
        UIApplication.shared.windows.first?.layer.add(transition, forKey: kCATransition)
        UIApplication.shared.windows.first?.rootViewController = nav
    }
    
    private func validateAnonymouslySignUp(image: UIImageView,name: String, email: String) -> Bool {
        
        if image.image?.isEqualToImage(image: UIImage(named: "placeHolder")!) == true  {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidImage.rawValue, comment: ""))
            return false
            
        } else if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyName.rawValue, comment: ""))
            return false
        } else if !name.isAlphanumeric {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidNameError.rawValue, comment: ""))
            return false
        } else  if email.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return false
        } else if !email.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return false
        }
        return true
    }
    
}
