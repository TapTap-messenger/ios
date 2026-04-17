//
//  ResetPassword.swift
//  TapTap
//
//  Created by cql213 on 08/04/24.
//

import UIKit

class ResetPasswordVC: UIViewController {
    
    //MARK: OUTLETS
    @IBOutlet weak var tfOldPassword: CustomTextField!
    @IBOutlet weak var tfConfirmPassword: CustomTextField!
    
    //MARK: PROPERTIES
    lazy var viewModel = AuthViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()

    }
   
    //MARK: ACTIONS
    @IBAction func didTapBackBtn(_ sender: Any){
        showSellerMenu()
    }
    @IBAction func didTapConfirmButton(_ sender: Any) {
        
        viewModel.resetPassword(oldPass: tfOldPassword.text ?? "", newPass: tfConfirmPassword.text ?? "") {
            self.navigationController?.popViewController(animated: true)
        }
    }
}
