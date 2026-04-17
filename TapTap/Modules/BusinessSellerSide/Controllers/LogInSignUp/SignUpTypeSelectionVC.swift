//
//  SignUpTypeSelectionVC.swift
//  TapTap
//
//  Created by cqlm2 on 18/06/24.
//

import UIKit
import SafariServices

class SignUpTypeSelectionVC: UIViewController, SFSafariViewControllerDelegate {
    
    
    @IBOutlet weak var btnRegisterPhone: UIButton!
    @IBOutlet weak var btnRegisterAnonymously: UIButton!
    @IBOutlet weak var nameTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var passwordTF: UITextField!
    @IBOutlet weak var confPassTF: UITextField!
    @IBOutlet weak var userNameAlertLabel: UILabel!
    @IBOutlet weak var nameVw: UIView!
    @IBOutlet weak var termLbl: UILabel!
    @IBOutlet weak var profileImage: UIImageView!
    
    private var viewModel = AuthViewModel()
    var isTermAccept = false
    var isUserNameAvailable = true
    private let selectedCountryCodes = ["AT", "BE", "BR", "CH", "DE" ,"ES", "FR", "IN", "IT", "KE", "NG", "NL", "PL", "PT","RO","ZA"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    @IBAction func btnShowPass(_ sender: UIButton) {
        sender.isSelected.toggle()
        passwordTF.isSecureTextEntry.toggle()
    }
    
    @IBAction func btnShowConfPass(_ sender: UIButton) {
        sender.isSelected.toggle()
        confPassTF.isSecureTextEntry.toggle()
    }
    
    @IBAction func btnCheckBox(_ sender: UIButton) {
        sender.isSelected.toggle()
        isTermAccept.toggle()
        print(isTermAccept)
    }
    
    @IBAction func btnPickImage(_ sender: UIButton) {
        ImagePicker().pickImage(self) { [weak self] (image) in
            self?.profileImage.image = image
            
        }
    }
    
    @IBAction func btnContinue(_ sender: UIButton) {
        self.emailSignUpAPI()
    }
    
    @IBAction func phoneBtnAction(_ sender: UIButton) {
        let stryBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = stryBoard.instantiateViewController(withIdentifier: "signUpWithPhoneVC") as? signUpWithPhoneVC else { return }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func anonymouslyBtnAction(_ sender: UIButton) {
        let stryBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stryBoard.instantiateViewController(withIdentifier: "AnonymouslyRegisterVC") as? AnonymouslyRegisterVC else { return }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func loginBtnAction(_ sender: UIButton) {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "LoginVC") as? LoginVC else { return }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        dismiss(animated: true)
    }
    
    
}
extension SignUpTypeSelectionVC {
    
    private func setup() {
        setAttributed()
        selectType = "personal"
        nameTF.delegate = self
        UserDefaults.standard.removeObject(forKey: DefaultKeys.lastBNBBalance.rawValue)
        UserDefaults.standard.removeObject(forKey: DefaultKeys.lastWalletBalance.rawValue)
        UserDefaults.standard.set(false, forKey: "isShowInstruction")
        UserDefaults.standard.set(false, forKey: "isShowHomeInstruction")
        UserDefaults.standard.set(false, forKey: "isShowUploadInstruction")
        UserDefaults.standard.set(false, forKey: "isShowJoinGroupInstruction")
        UserDefaults.standard.set(false, forKey: "didShowInstructionWithStory")
        UserDefaults.standard.set(false, forKey: "didShowInstructionWithGroup")
        UserDefaults.standard.set(false, forKey: "didShowInstructionWithoutGroup")
        
        Store.defaultEmoji = ["👍","❤️","😂","😲","😢","😡"]
        shouldShowSwapAlert = true
        Store.userTOTP = nil
        SecItemDelete([kSecClass: kSecClassGenericPassword] as CFDictionary)
        SocketIOManager.sharedInstance.socket.disconnect()
        CoreDataHelper.shared.clearAllDataWithoutRestart()
        if let locale = Locale.current.regionCode {
            if selectedCountryCodes.contains(locale.capitalized.uppercased()) {
                btnRegisterPhone.isHidden = false
            } else {
                btnRegisterPhone.isHidden = true
            }
        } else {
            btnRegisterPhone.isHidden = false
        }
        
    }
    
    private func setAttributed() {
        //С регистрацията си вие се съгласявате с нашите условия за ползване и политика за поверителност
        //условия за обслужване
        //политика за поверителност
        let fullText = NSLocalizedString("By signing up, you agree to our terms of service and privacy policy", comment: "")
        let tappablePart1 = NSLocalizedString("terms of service", comment: "")
        let tappablePart2 = NSLocalizedString("privacy policy", comment: "")

        let font = UIFont(name: "SpaceGrotesk-Regular", size: 12) ??  UIFont.systemFont(ofSize: 12, weight: .regular)
        let font2 = UIFont(name: "SpaceGrotesk-Medium", size: 12) ??  UIFont.systemFont(ofSize: 12, weight: .medium)
        let attributedColor = AppColors.yellowNew.value
        let attributedString = NSMutableAttributedString(string: fullText)
        attributedString.addAttribute(.font, value: font, range: NSRange(location: 0, length: fullText.count))
        attributedString.addAttribute(.foregroundColor, value: UIColor.lightGray, range: NSRange(location: 0, length: fullText.count))
        
        // Style first tappable part
        if let range1 = fullText.range(of: tappablePart1) {
            let nsRange1 = NSRange(range1, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: attributedColor, range: nsRange1)
            attributedString.addAttribute(.font, value: font2, range: nsRange1)
        }
        
        // Style second tappable part
        if let range2 = fullText.range(of: tappablePart2) {
            let nsRange2 = NSRange(range2, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: attributedColor, range: nsRange2)
            attributedString.addAttribute(.font, value: font2, range: nsRange2)
        }
        
        termLbl.attributedText = attributedString
        termLbl.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(labelTapped(_:)))
        termLbl.addGestureRecognizer(tapGesture)
        
    }
    
    @objc func labelTapped(_ gesture: UITapGestureRecognizer) {
         guard let text = termLbl.attributedText?.string else { return }

         let tappablePart1 = NSLocalizedString("terms of service", comment: "")
         let tappablePart2 = NSLocalizedString("privacy policy", comment: "")
         var urlString = ""
         let tapLocation = gesture.location(in: termLbl)

         if isTapOnText(label: termLbl, text: text, tapLocation: tapLocation, targetText: tappablePart1) {
             print("Tapped on '\(tappablePart1)'")
             urlString = "https://taptap.chat/pages/terms_conditions.html"
         } else if isTapOnText(label: termLbl, text: text, tapLocation: tapLocation, targetText: tappablePart2) {
             print("Tapped on '\(tappablePart2)'")
             urlString = "https://taptap.chat/pages/privacy_policy.html"
         }
        
        guard let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) else {
            return
        }
        let vc = SFSafariViewController(url: url)
        vc.delegate = self
        vc.modalPresentationStyle = .pageSheet
        self.present(vc, animated: true)
        
        
     }
    
    
     private func emailSignUpAPI() {
        if self.isUserNameAvailable == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.notAvailbleName.rawValue, comment: "") )
            return
        }
         viewModel.signupApi(username: nameTF.text ?? "", profileImage: self.profileImage.image ?? UIImage(), email: emailTF.text ?? "", password: passwordTF.text ?? "", confirmPassword: confPassTF.text ?? "", isTermAccepted: isTermAccept) { [weak self] data in
            guard let self =  self else { return }
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "VerificationVC") as! VerificationVC
             vc.otpType = "2"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}
extension SignUpTypeSelectionVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        switch textField {
        case nameTF:
            if let text = textField.text,
               let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange,with: string)
                let trimmedString = updatedText.trimmingCharacters(in: .whitespaces)
                if !trimmedString.isEmpty {
                    self.viewModel.checkUserName(username: trimmedString) { [weak self] isAvailable in
                        guard let self = self else { return }
                        if isAvailable == false {
                            self.userNameAlertLabel.isHidden = false
                            self.nameVw.layer.borderColor = AppColors.chatDeleteColor.value.cgColor
                            self.nameVw.layer.borderWidth = 1
                            self.isUserNameAvailable = false
                        } else {
                            self.nameVw.layer.borderWidth = 0
                            self.userNameAlertLabel.isHidden = true
                            self.isUserNameAvailable = true
                        }
                    }
                } else {
                    self.nameVw.layer.borderWidth = 0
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
