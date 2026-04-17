//
//  DashboadVC.swift
//  TapTap
//
//  Created by cql136 on 03/08/22.
//

import UIKit

class DashboadVC: UIViewController, SideMenuDelegate {
    func removeSideMenu() {
        removeMenu {
        }
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var SideMenuBnt : UIButton!
    @IBOutlet weak var noDatalbl : UILabel!
    @IBOutlet weak var orderNolbl : UILabel!
    @IBOutlet weak var orderDatelbl : UILabel!
    @IBOutlet weak var customerNamelbl : UILabel!
    @IBOutlet weak var orderAmountlbl : UILabel!
    @IBOutlet weak var orderVw : UIView!
    @IBOutlet weak var lblTotalCredits: UILabel!
    @IBOutlet weak var lblTodayTakern: UILabel!
    @IBOutlet weak var segemntCntrl: UISegmentedControl!
    //MARK: - LIFE CYCLE
    lazy var getProfileData = AuthViewModel()
    lazy var viewModel = OrderListingViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        segemntCntrl.selectedSegmentIndex = 1
        let font = UIFont.boldSystemFont(ofSize: 14)
        segemntCntrl.setTitleTextAttributes([NSAttributedString.Key.font : font], for: .normal)
        segemntCntrl.setTitleTextAttributes([NSAttributedString.Key.font : font], for: .selected)
        setDarkModelayout()
        setup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setUpData()
        segemntCntrl.selectedSegmentIndex = Store.userDetails?.role == 3 ? 0 : 1
        self.tabBarController?.tabBar.isHidden = false
    }
    
    
   func setUpData(){
       viewModel.orderListingApi(dateFrom: 0, dateTo: 0,showLoader: true,pageNumber: 1,totalItemPerPage: 15,isLoading: false) { resp in
           self.noDatalbl.isHidden = resp?.count == 0 ? false : true
           self.orderVw.isHidden = resp?.count == 0 ? true : false
           self.orderNolbl.text = resp?.first?.orderNo ?? ""
           self.orderAmountlbl.text = "$\(resp?.first?.netAmount ?? "")"
           self.translateText(text: resp?.first?.customer?.name ?? "", lable: self.customerNamelbl)
           //self.customerNamelbl.text = resp?.first?.customer?.name ?? ""
           self.orderDatelbl.text = resp?.first?.deliveryDate ?? ""
           self.getWalletData()
       }
    }
    
    private func getWalletData(){
        getProfileData.getOtherProfile(id: Store.userDetails?.id ?? 0) { resp in
            self.lblTotalCredits.text = "$ \(resp?.userDetail?.wallet ?? 0)"
            self.lblTodayTakern.text = "$ \(resp?.userDetail?.takenToday ?? 0)"
        }
    }
    
    
    //MARK: - ACTION
    
    @IBAction func segmentAction(_ sender: UISegmentedControl) {
        
        if sender.selectedSegmentIndex == 0 {
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "CreateStorePopupVC") as? CreateStorePopupVC else { return }
            vc.modalPresentationStyle = .overCurrentContext
           vc.createStore = { [weak self] isCreate in
               guard let self = self else { return }
               if !isCreate {
                   sender.selectedSegmentIndex = 1
               } else {
                   getProfileData.changeRoleAPI(role: 3) {
                       Store.userDetails?.role = 3
                       selectType = "seller"
                       selectTypeInt = 3
                       self.rootPush(Index: 1, explorePopupValue: true)
                   }
               }
           }
          self.present(vc, animated: true)
        } else {
            getProfileData.changeRoleAPI(role: 1) {
                Store.userDetails?.role = 1
                selectType = "personal"
                selectTypeInt = 1
                self.rootPush(Index: 1, explorePopupValue: false)
            }
        }
    }
    
    
    @IBAction func btnGoToHome(_ sender: UIButton) {
//        let vc = storyboard?.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//        vc.hidesBottomBarWhenPushed = true
//        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {
        showSellerMenu()
    }
    @IBAction func btnOrder(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "OrdersViewAllVC") as! OrdersViewAllVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnAddnewProduct(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "CustomProductSetupVC") as! CustomProductSetupVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnMyProduct(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "SellerProductVC") as! SellerProductVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK: - FUNCTION
    func setup() {
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }}
extension DashboadVC {
        func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            SideMenuBnt.tintColor = .white
        } else {
            SideMenuBnt.tintColor = .black}}
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            SideMenuBnt.tintColor = .white
        } else {
            SideMenuBnt.tintColor = .black
            // Reset to default color in light mode
        }
    }
}
extension DashboadVC {

    private func translateText(text: String,lable: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    lable.text = translatedText
                }else {
                    lable.text = text
                }
            }
        }
    }
}
