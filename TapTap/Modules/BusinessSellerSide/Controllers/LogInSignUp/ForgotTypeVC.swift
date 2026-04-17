//
//  ForgotTypeVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/08/24.
//

import UIKit

class ForgotTypeVC: UIViewController {
    
    @IBOutlet weak var emailBtn: UIButton!
    @IBOutlet weak var anonymouslyBtn: UIButton!
    @IBOutlet weak var continueBtn: UIButton!
    
    var forgotType: Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        emailBtn.layer.borderColor = AppColors.yellowNew.value.cgColor
        anonymouslyBtn.layer.borderColor = AppColors.yellowNew.value.cgColor
    }
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnemailAction(_ sender: UIButton){
        emailBtn.layer.borderWidth = 3
        anonymouslyBtn.layer.borderWidth = 0
        forgotType = 1
    }
    
    @IBAction func btnanonymouslyAction(_ sender: UIButton){
        anonymouslyBtn.layer.borderWidth = 3
        emailBtn.layer.borderWidth = 0
        forgotType = 2
    }
    
    @IBAction func btnContinueAction(_ sender: UIButton){
        if let forgotType {
            if forgotType == 1 {
                let story = UIStoryboard(name: "Main", bundle: nil)
                let vc  = story.instantiateViewController(withIdentifier: "ForgotPasswordVC") as! ForgotPasswordVC
                self.navigationController?.pushViewController(vc, animated: true)
            } else {
                let story = UIStoryboard(name: "PersonalUse", bundle: nil)
                let vc  = story.instantiateViewController(withIdentifier: "AnonymousForgotPassVC") as! AnonymousForgotPassVC
                self.navigationController?.pushViewController(vc, animated: true)
            }
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select forgot type", comment: ""))
        }
    }
    
    
}
