//
//  ForgotPasswordVC.swift
//  TapTap
//
//  Created by CQL on 03/08/23.
//

import UIKit
import SafariServices

class ForgotPasswordVC: UIViewController, SFSafariViewControllerDelegate {

    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        dismiss(animated: true)
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfEmail: UITextField!
    @IBOutlet weak var btnSend: UIButton!
    @IBOutlet weak var btnBackIcon: UIButton!
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    //MARK: - ACTION
    @IBAction func btnForgotPassword(_ sender: UIButton) {
        postApi()
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSupport(_ sender: UIButton) {
        guard let url = URL(string: "https://taptap.chat/pages/contact.html"), UIApplication.shared.canOpenURL(url) else { return }
        let vc = SFSafariViewController(url: url)
        vc.delegate = self
        vc.modalPresentationStyle = .pageSheet
        self.present(vc, animated: true)
    }
    
}

//MARK: - API'S
extension ForgotPasswordVC {
    private func postApi(){
        viewModel.forGotpassword(email: self.tfEmail.text ?? "", role: selectTypeInt) { [weak self] in
            guard let self = self else { return }
            CommonUtilities.shared.showAlertSingleAction(message: NSLocalizedString("Please check your mail.", comment: "")) { [weak self] data in
                guard let self = self else { return }
                for controller in self.navigationController!.viewControllers as Array {
                    if controller.isKind(of: LoginVC.self) {
                        self.navigationController!.popToViewController(controller, animated: true)
                        break
                    }
                }
            }
        }
    }

}
