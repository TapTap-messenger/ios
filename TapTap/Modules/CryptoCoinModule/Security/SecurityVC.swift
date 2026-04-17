//
//  SecurityVC.swift
//  TapTap
//
//  Created by cqlm2 on 25/03/25.
//

import UIKit

class SecurityVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    
    @IBAction func btnEditAction(_ sender: UIButton){
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "ActivateAuthenticatorVC") as? ActivateAuthenticatorVC else { return }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
}
