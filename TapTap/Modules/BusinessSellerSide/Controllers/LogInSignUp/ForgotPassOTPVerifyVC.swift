//
//  AnonymousForgotPassVerifyVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/08/24.
//

import UIKit

class ForgotPassOTPVerifyVC: UIViewController {
        
    @IBOutlet weak var otpTextField1 : UITextField!
    @IBOutlet weak var otpTextField2 : UITextField!
    @IBOutlet weak var otpTextField3 : UITextField!
    @IBOutlet weak var otpTextField4 : UITextField!
    @IBOutlet weak var timerLbl : UILabel!
    @IBOutlet weak var btnResend : UIButton!
    
    var viewModel = AuthViewModel()
    var email: String?
   // var count = 30
   // var resendTimer = Timer()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        otpTextField1.delegate = self
        otpTextField2.delegate = self
        otpTextField3.delegate = self
        otpTextField4.delegate = self
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setObserver()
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
    
    @IBAction func btnContinue(_ sender: Any) {
        verifyOTP()
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnResendCode(_ sender: Any) {
        otpTextField1.text = ""
        otpTextField2.text = ""
        otpTextField3.text = ""
        otpTextField4.text = ""
        self.viewModel.otpResendApi(type: "2") { [weak self] in
            guard let self = self else { return }
           // self.count  = 30
           // self.resendTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.update), userInfo: nil, repeats: true)
        }
    }
    
}

extension ForgotPassOTPVerifyVC : UITextFieldDelegate {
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
        
    }
    
    @objc func textFieldDidChange(textField: UITextField) {
        let text = textField.text
        if  text?.count == 1 {
            switch textField{
            case otpTextField1:
                otpTextField2?.becomeFirstResponder()
            case otpTextField2:
                otpTextField3?.becomeFirstResponder()
            case otpTextField3:
                otpTextField4?.becomeFirstResponder()
            case otpTextField4:
                otpTextField1.resignFirstResponder()
                verifyOTP()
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
    

extension ForgotPassOTPVerifyVC {
    private func verifyOTP() {
        let finalOtp = "\(self.otpTextField1.text ?? "")\(self.otpTextField2.text ?? "")\(self.otpTextField3.text ?? "")\(self.otpTextField4.text ?? "")"
        if finalOtp == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyOtp.rawValue, comment: ""))
        }
        if finalOtp.count <= 3 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidOtp.rawValue, comment: ""))
          
        } else {
            viewModel.forgotOTPVerifyAPI(otp: Int(finalOtp) ?? 0,email: email ?? "") { [weak self] uniqueId, userName in
                guard let self = self else { return }
                 let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = storyBoard.instantiateViewController(withIdentifier: "ForgotQRVC") as? ForgotQRVC else { return }
                vc.uniqueId = uniqueId
                vc.userName = userName
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
}
