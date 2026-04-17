//
//  VerificationVC.swift
//  TapTap
//
//  Created by cql199 on 21/07/22.
//

import UIKit

class VerificationVC: UIViewController {
    
    //MARK: - Outlets
    @IBOutlet weak var otpTextField1 : UITextField!
    @IBOutlet weak var otpTextField2 : UITextField!
    @IBOutlet weak var otpTextField3 : UITextField!
    @IBOutlet weak var otpTextField4 : UITextField!
    @IBOutlet weak var timerLbl : UILabel!
    @IBOutlet weak var btnResend : UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    var otpData = Int()
    var otpType = String()
   // var count = 30
   // var resendTimer = Timer()
    
    //MARK:  - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        titleLbl.text = otpType == "1" ? NSLocalizedString("Enter verification code sent to phone", comment: "") : NSLocalizedString("Enter verification code sent to email.", comment: "")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setObserver()
    }
    
    
    
    //MARK: - ACTION
    
    @IBAction func btnResendOTP(_ sender: Any) {
        otpTextField1.text = ""
        otpTextField2.text = ""
        otpTextField3.text = ""
        otpTextField4.text = ""
        self.viewModel.otpResendApi(type: self.otpType) { [weak self] in
            guard let self = self else { return }
          //  self.count  = 30
          //  self.resendTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.update), userInfo: nil, repeats: true)
        }
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnContinue(_ sender: Any) {
        verifyOtpApi()
    }
}

//MARK: - EXTENSION TEXTEFIELD DELEGATE
extension VerificationVC  {
    //MARK: - FUNCTION
    private func setup() {
        otpTextField1.delegate = self
        otpTextField2.delegate = self
        otpTextField3.delegate = self
        otpTextField4.delegate = self
        btnResend.isHidden = false
    }
    
    private func setObserver() {
        otpTextField1.becomeFirstResponder()
        otpTextField1.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        otpTextField2.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        otpTextField3.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        otpTextField4.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
    }
    
//    @objc private func update() {
//        if (count > 0) {
//            count = count - 1
//            timerLbl.text = "Resend otp in \(count.description) sec"
//            btnResend.setTitleColor(.lightGray, for: .normal)
//            btnResend.isUserInteractionEnabled = false
//        } else {
//            timerLbl.text = ""
//            btnResend.setTitleColor(AppColors.yellowNew.value, for: .normal)
//            resendTimer.invalidate()
//            btnResend.isUserInteractionEnabled = true
//        }
//    }
    
}

//MARK: Extention textFldDelegate
extension VerificationVC: UITextFieldDelegate {
    //MARK: - FUNCTIONS
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        return false
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let maxLength = 1
        let currentString: NSString = textField.text! as NSString
        let newString: NSString =
        currentString.replacingCharacters(in: range, with: string) as NSString
        if range.location == 0 && (string == " ") {
            return false
        }
        
        if newString.length <= maxLength {
            return true
        } else {
            self.textFieldDidChange(textField: textField)
            return false
        }
        
        if textField == otpTextField1 {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        else if textField == otpTextField2 {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        else if textField == otpTextField3 {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        else if textField == otpTextField4 {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        return true
        
    }
    
    @objc func textFieldDidChange(textField: UITextField) {
        let text = textField.text
        if text?.count == 1 {
            switch textField{
            case otpTextField1:
                otpTextField2?.becomeFirstResponder()
            case otpTextField2:
                otpTextField3?.becomeFirstResponder()
            case otpTextField3:
                otpTextField4?.becomeFirstResponder()
            case otpTextField4:
                otpTextField1.resignFirstResponder()
            default: break
            }
        }
        
        if  text?.count == 0 {
            switch textField{
            case otpTextField1:
                otpTextField1?.becomeFirstResponder()
            case otpTextField2:
                otpTextField1?.becomeFirstResponder()
            case otpTextField3 :
                otpTextField2?.becomeFirstResponder()
            case otpTextField4:
                otpTextField3?.becomeFirstResponder()
            default: break
            }
        }
    }
    
}

// MARK: - API'S
extension VerificationVC {
    private func verifyOtpApi() {
        let finalOtp = "\(self.otpTextField1.text ?? "")\(self.otpTextField2.text ?? "")\(self.otpTextField3.text ?? "")\(self.otpTextField4.text ?? "")"
        if finalOtp == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyOtp.rawValue, comment: ""))
        }
        if finalOtp.count <= 3 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidOtp.rawValue, comment: ""))
        } else {
            let email = (self.otpType == "2") ? (Store.userDetails?.email ?? "") : ""
            self.viewModel.otpVerifyaApi(email: email, otp: finalOtp) { [weak self] in
                guard let self = self else { return }
                Store.userDetails?.verified = 1
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.OtpSuccess.rawValue, comment: ""), isSuccess: .success)
                if Store.userDetails?.name == ""  {
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier: "UploadInfoVC") as! UploadInfoVC
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    Store.autoLogin = true
                    let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                    let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    redViewController.selectedIndex = 1
                    let nav = UINavigationController(rootViewController: redViewController)
                    nav.isNavigationBarHidden = true
                    let transition = CATransition()
                    transition.duration = 0.5
                    transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
                    transition.type = CATransitionType.push
                    transition.subtype = CATransitionSubtype.fromTop
                    UIApplication.shared.windows.first?.layer.add(transition, forKey: kCATransition)
                    UIApplication.shared.windows.first?.rootViewController = nav
                }
            }
        }
    }
}
