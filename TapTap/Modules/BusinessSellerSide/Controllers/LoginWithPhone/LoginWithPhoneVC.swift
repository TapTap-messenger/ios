//
//  LoginWithPhoneVC.swift
//  TapTap
//
//  Created by cqlm2 on 15/07/25.
//

import UIKit
import CountryPickerView

class LoginWithPhoneVC: UIViewController {
    
    @IBOutlet weak var codeTf: UILabel!
    @IBOutlet weak var phoneTf: UITextField!
    
    var countryPickerView = CountryPickerView()
    var viewModel = AuthViewModel()
    let selectedCountryCodes = ["AT", "BE", "BR", "CH", "DE" ,"ES", "FR", "IN", "IT", "KE", "NG", "NL", "PL", "PT","RO","ZA"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        countryPickerView.delegate = self
        phoneTf.keyboardType = .numberPad
        phoneTf.delegate = self
      
    }
    
    
    
    
    @IBAction func btnCountryCodeAction(_ sender: UIButton){
        countryPickerView.showCountriesList(from: self)
    }
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnContinueAction(_ sender: UIButton) {
        self.loginWithPhone()
    }
    
    @IBAction func btnSignInEmail(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSignInAnonymously(_ sender: UIButton) {
        anonymouslyLoginOption()
    }
    
}

extension LoginWithPhoneVC : UITextFieldDelegate, CountryPickerViewDelegate {
    
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        if selectedCountryCodes.contains(country.code) {
            self.codeTf.text = country.phoneCode
        } else {
            CommonUtilities.shared.showAlert(message: "\(country.name) \(NSLocalizedString("is not avaialble", comment: ""))")
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return range.location <= 11
    }
    
}
extension LoginWithPhoneVC {
    
    private func loginWithPhone() {
        viewModel.loginWithNumberApi(countryCode: codeTf.text ?? "", phone: phoneTf.text ?? "") { [weak self] data in
            guard let self = self else { return }
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "VerificationVC") as! VerificationVC
            vc.otpType = "1"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    private func anonymouslyLogin(with hint: String) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "UploadQRVC") as? UploadQRVC else { return }
        vc.accessibilityHint = hint
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func anonymouslyLoginOption() {
        let alert = UIAlertController(title: appName, message: nil, preferredStyle: .actionSheet)
        let loginQR = UIAlertAction(title: NSLocalizedString("Sign in with QR Code   ", comment: ""), style: UIAlertAction.Style.default) { [weak self] (data) in
            self?.anonymouslyLogin(with: "QR")
        }
        
        let loginKey = UIAlertAction(title: NSLocalizedString("Sign In with Private Key", comment: ""), style: UIAlertAction.Style.default) { [weak self] (data) in
            self?.anonymouslyLogin(with: "PrivateKey")
        }
        let cancel = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: nil)
        loginQR.setValue(UIColor.white, forKey: "titleTextColor")
        loginKey.setValue(UIColor.white, forKey: "titleTextColor")
        cancel.setValue(UIColor.white, forKey: "titleTextColor")
        alert.addAction(loginQR)
        alert.addAction(loginKey)
        alert.addAction(cancel)
        self.present(alert, animated: true)
    }
    
    private func getCurrentCountryCode() {
        if let countryCode = (Locale.current as NSLocale).object(forKey: .countryCode) as? String {
            let countryData =  countryPickerView.getCountryByCode(countryCode)
            codeTf.text = countryData?.phoneCode
        }
    }
    
}
