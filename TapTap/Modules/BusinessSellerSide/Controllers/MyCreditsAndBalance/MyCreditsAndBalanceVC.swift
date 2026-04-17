//
//  MyCreditsAndBalanceVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit

class MyCreditsAndBalanceVC: UIViewController {
    
    //MARK:  - OUTLETS
//    @IBOutlet weak var addWalletCreditTF: CustomTextField!
//    @IBOutlet weak var availableBalanceTF: CustomTextField!
//    @IBOutlet weak var keywordTF: CustomTextField!
//    @IBOutlet weak var bothDebtAndCreditTF: CustomTextField!
//    @IBOutlet weak var dateFromTF: CustomTextField!
//    @IBOutlet weak var tillTodayTF: CustomTextField!
    @IBOutlet weak var BtnNavigationBar: UIButton!
    @IBOutlet weak var lblBalance: UILabel!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABELS
    private var viewModel = AuthViewModel()
    private var dataModel = ProfileModelBody()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        getProfile()
        setDarkModelayout()
    }
    
    //MARK: - FUNCTION
    func setup() {
        if selectType == "seller" {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Seller", comment: ""), for: .normal)
        }  else {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Buyer", comment: ""), for: .normal)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: UIButton) {
//        if selectType == "personal" {
//            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//            let vcToShow = storyBoard.instantiateViewController(withIdentifier: "SideMenuTableVC") as! SideMenuTableVC
//            self.view.addSubview(vcToShow.view)
//            self.addChild(vcToShow)
//        } else {
//            NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
//        }
        showSellerMenu()
    }
    @IBAction func btnPayOff(_ sender: Any) {
    }
    @IBAction func btnAddMoney(_ sender: Any) {
    }
    @IBAction func btnSearch(_ sender: Any) {
    }
    @IBAction func btnClear(_ sender: Any) {
    }
    
}
//MARK: - GET PROFILE INFO
extension MyCreditsAndBalanceVC {
    private func getProfile(){
        viewModel.getProfile { data in
            self.dataModel = data ?? ProfileModelBody()
            self.lblBalance.text = "\(self.dataModel.wallet ?? 0) $"
        }
    }
    
    
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
          } else {
              backLogo.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              backLogo.tintColor = .white
          } else {
              backLogo.tintColor = .black
          }
      }
}
