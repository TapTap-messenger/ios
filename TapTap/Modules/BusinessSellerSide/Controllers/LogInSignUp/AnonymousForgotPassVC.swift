//
//  AnonymousForgotPassVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/08/24.
//

import UIKit
import SafariServices

class AnonymousForgotPassVC: UIViewController, SFSafariViewControllerDelegate {
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        dismiss(animated: true)
    }
    
    @IBOutlet weak var tfEmail: UITextField!
    var viewModel = AuthViewModel()
    
    
    @IBAction func btnForgotPassword(_ sender: UIButton) {
        if tfEmail.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return
        } else if !Validation().validateEmailId(emailID: tfEmail.text ?? "") {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return
        }
        viewModel.anonymousForgotAPI(email: tfEmail.text ?? "") { [weak self] in
            guard let self = self else { return }
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "ForgotPassOTPVerifyVC") as? ForgotPassOTPVerifyVC else { return }
            vc.email = self.tfEmail.text ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSupport(_ sender: UIButton) {
        guard let url = URL(string: "https://taptap.chat/pages/contact.html"), UIApplication.shared.canOpenURL(url) else {
            return
        }
        let vc = SFSafariViewController(url: url)
        vc.delegate = self
        vc.modalPresentationStyle = .pageSheet
        self.present(vc, animated: true)
    }
    
}
