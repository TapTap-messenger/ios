//
//  ManageYourShopVC.swift
//  TapTap
//
//  Created by CQL on 07/08/23.
//

import UIKit

class ManageYourShopVC: UIViewController {
    
    //MARK: - OUTLETS
    
    //MARK: - VARIABLES
     var callBackOKBtn : (()->())?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
            
    }
    
    //MARK: - ACTION
    @IBAction func btnOKAction(_ sender: UIButton) {
        self.dismiss(animated: true){
            self.callBackOKBtn?()
        }
    }
}


