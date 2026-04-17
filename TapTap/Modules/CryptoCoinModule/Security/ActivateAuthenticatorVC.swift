//
//  ActivateAuthenticatorVC.swift
//  TapTap
//
//  Created by cqlm2 on 25/03/25.
//

import UIKit

class ActivateAuthenticatorVC: UIViewController {

    var viewModel = WalletViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnActivateAction(_ sender: UIButton){
        if let totp = Store.userTOTP , totp != "" {
            NotificationCenter.default.post(name: Notification.Name("activateAuth"), object: nil,userInfo: ["isActivate":true])
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "AssociateAauthenticatorVC") as? AssociateAauthenticatorVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.otpURL = totp
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            self.viewModel.enable2FA { [weak self] result, code in
                guard let self = self else { return }
                switch result {
                case .success(let response):
                    print("enable2FA API response")
                    DispatchQueue.main.async {
                        if let otpURL = response.otpURL {
                            Store.userTOTP = otpURL
                            NotificationCenter.default.post(name: Notification.Name("activateAuth"), object: nil,userInfo: ["isActivate":true])
                            let stry = UIStoryboard(name: "Payments", bundle: nil)
                            guard let vc = stry.instantiateViewController(withIdentifier: "AssociateAauthenticatorVC") as? AssociateAauthenticatorVC else { return }
                            vc.hidesBottomBarWhenPushed = true
                            vc.otpURL = otpURL
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                case .failure(let error): print("enable2FA API error--",error.localizedDescription)
                }
            }
        }
        
    }

}
