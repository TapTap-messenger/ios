//
//  ChangeAccountVC.swift
//  TapTap
//
//  Created by cqlm2 on 14/08/24.
//

import UIKit

class ChangeAccountVC: UIViewController {
    var authViewModel = AuthViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func showMenuAction(_ sender: UIButton){
        showSellerMenu()
    }
    @IBAction func sellerAction(_ sender: UIButton){
        if Store.userDetails?.role == 3 {
            self.rootPush(Index: 1, explorePopupValue: true)
        } else {
            authViewModel.changeRoleAPI(role: 3) {
                Store.userDetails?.role = 3
                selectType = "seller"
                selectTypeInt = 3
                self.rootPush(Index: 1, explorePopupValue: true)
            }
        }
    }
    @IBAction func buyerAction(_ sender: UIButton){
        if Store.userDetails?.role == 1 {
            self.rootPush(Index: 1, explorePopupValue: false)
        } else {
            authViewModel.changeRoleAPI(role: 1) {
                Store.userDetails?.role = 1
                selectType = "personal"
                selectTypeInt = 1
                self.rootPush(Index: 1, explorePopupValue: true)
            }
        }
    }

}
