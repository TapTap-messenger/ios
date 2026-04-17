//
//  signUpWithPhoneVC.swift
//  TapTap
//
//  Created by cqlm2 on 18/06/24.
//

import UIKit
import CountryPickerView
import SafariServices

class signUpWithPhoneVC: UIViewController {
    
    @IBOutlet weak var codeTf: UILabel!
    @IBOutlet weak var phoneTf: UITextField!
    @IBOutlet weak var btnCheckBox: UIButton!
    @IBOutlet weak var termLbl: UILabel!
    
    var countryPickerView = CountryPickerView()
    var viewModel = AuthViewModel()
    var isTermAccept = false
    let selectedCountryCodes = ["AT", "BE", "BR", "CH", "DE" ,"ES", "FR", "IN", "IT", "KE", "NG", "NL", "PL", "PT","RO","ZA"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        countryPickerView.delegate = self
        phoneTf.keyboardType = .numberPad
        phoneTf.delegate = self
        setAttributed()
    }
    
    private func getCurrentCountryCode() {
        if let countryCode = (Locale.current as NSLocale).object(forKey: .countryCode) as? String {
            let countryData =  countryPickerView.getCountryByCode(countryCode)
            codeTf.text = countryData?.phoneCode
        }
    }
    
    @IBAction func checkBoxBtn(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        isTermAccept.toggle()
    }
    
    @IBAction func btnCountryCodeAction(_ sender: UIButton){
        countryPickerView.showCountriesList(from: self)
    }
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnContinueAction(_ sender: UIButton) {
        viewModel.signupWithPhone(profileImage: UIImage(), countryCode: self.codeTf.text ?? "", phone: phoneTf.text ?? "",isTermSelected: isTermAccept) { [weak self] resp in
            guard let self = self else { return }
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "VerificationVC") as! VerificationVC
            vc.otpType = "1"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnSignUpEmail(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSignUpAnonymously(_ sender: UIButton) {
        let stryBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stryBoard.instantiateViewController(withIdentifier: "AnonymouslyRegisterVC") as? AnonymouslyRegisterVC else { return }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}


extension signUpWithPhoneVC : UITextFieldDelegate, CountryPickerViewDelegate, SFSafariViewControllerDelegate {
    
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
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        dismiss(animated: true)
    }
    
}

extension signUpWithPhoneVC {
    
    private func setAttributed() {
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
    
}
