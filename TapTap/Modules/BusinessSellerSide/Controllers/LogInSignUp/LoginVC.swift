//
//  LoginVC.swift
//  TapTap
//
//  Created by cql199 on 20/07/22.
//

import UIKit

import CountryPickerView
import CryptoKit
import SafariServices

class LoginVC: UIViewController, SFSafariViewControllerDelegate {
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        dismiss(animated: true)
    }
    
    //MARK: - OUTLETS
    
    @IBOutlet weak var btnContinue: UIButton!
    @IBOutlet weak var passwordTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var btnPhone: UIButton!
    
    //MARK: - VARIABLES
    private let viewModel = AuthViewModel()
    private let selectedCountryCodes = ["AT", "BE", "BR", "CH", "DE" ,"ES", "FR", "IN", "IT", "KE", "NG", "NL", "PL", "PT","RO","ZA"]
    //MARK:  - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        if let locale = Locale.current.regionCode {
            if selectedCountryCodes.contains(locale.capitalized.uppercased()) {
                btnPhone.isHidden = false
            } else {
                btnPhone.isHidden = true
            }
        } else {
            btnPhone.isHidden = false
        }
    }
    
    //MARK: - ACTION
    @IBAction func showPassword(_ sender: UIButton) {
        sender.isSelected.toggle()
        passwordTF.isSecureTextEntry.toggle()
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
    
    
    @IBAction func btnAnonymouslylogin(_ sender: UIButton) {
        self.anonymouslyLoginOption()
    }
    
    @IBAction func btnPhonelogin(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "LoginWithPhoneVC") as? LoginWithPhoneVC else { return }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnContinue(_ sender: UIButton) {
        self.emailLoginApi()
    }
    
    @IBAction func btnForgotPassword(_ sender: UIButton) {
        let story = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = story.instantiateViewController(withIdentifier: "ForgotTypeVC") as! ForgotTypeVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnSignUp(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

    
}


//MARK: - API
extension LoginVC {
    // login with email
    private func emailLoginApi() {
        viewModel.loginApi(email: emailTF.text ?? "", password: passwordTF.text ?? "") { [weak self] data in
            guard let self = self else { return }
            selectType = data?.role == 1 ? "personal" : "seller"
            if Store.userDetails?.verified == 0 {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "VerificationVC") as! VerificationVC
                vc.otpType = "2"
                self.navigationController?.pushViewController(vc, animated: true)
            }
            else if Store.userDetails?.name == "" {
                let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                let vc = storyBoard.instantiateViewController(withIdentifier: "UploadInfoVC") as! UploadInfoVC
                self.navigationController?.pushViewController(vc, animated: true)
            } else {
                Store.autoLogin = true
                let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                redViewController.selectedIndex = 1
                explorePopup = true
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

    
}


