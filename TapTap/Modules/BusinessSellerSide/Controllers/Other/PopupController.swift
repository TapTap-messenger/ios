//
//  PopupController.swift
//  TapTap
//
//  Created by deeksha.sharma on 12/08/22.
//

import UIKit

class PopupController: UIViewController {
    
    @IBOutlet weak var btnSecurity: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    var dashBoardCallBack : ((String)->())?
    var logoutCallBack : (()->())?
    var profileCallBack : (()->())?
    var securityCallBack : (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    @IBAction func btnProfileAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.profileCallBack?()
        }
    }
    
    @IBAction func btnDashboardAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.dashBoardCallBack?(selectType)
        }
    }
    
    @IBAction func btnSecurityAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.securityCallBack?()
        }
    }
    
    @IBAction func btnSignOutAction(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.logoutCallBack?()
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)
        }
    }
}

//MARK: - LOGOUT API
extension PopupController {
         func logoutApiCall(){
        viewModel.logOutApi {
            Store.autoLogin = false
            Store.userDetails = nil
            Store.cryptoData = nil
            Store.authKey = nil
            UserDefaults.standard.set(false, forKey: "isWalletRegister")
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
            let nav = UINavigationController.init(rootViewController: redViewController)
            nav.isNavigationBarHidden = true
            UIApplication.shared.windows.first?.rootViewController = nav
        }
    }
}
