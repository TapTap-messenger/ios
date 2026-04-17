//
//  ShopDetailsVC.swift
//  TapTap
//
//  Created by cql199 on 22/07/22.
//

import UIKit

class ShopDetailsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var btnGenrally: UIButton!
    @IBOutlet weak var generallyBottomVw: UIView!
    @IBOutlet weak var mediaBottomVw: UIView!
    @IBOutlet weak var pickupBottomVw: UIView!
    @IBOutlet weak var languageBottomVw: UIView!
    @IBOutlet weak var btnMedia: UIButton!
    @IBOutlet weak var btnPickupAdd: UIButton!
    @IBOutlet weak var btnLanguage: UIButton!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - LIFE CYCLE
    var isGenerallyFilled = false
    var ispickUpFilled = false
    var shopId: Int?
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        pushToShopDetailsGenerallyVC()
        setDarkModelayout()
    }
    
    //MARK: - FUNCTIONS
    
    //MARK: - ACTION
    @IBAction func btnSlideMenu(_ sender: UIButton) {
        showSellerMenu()
    }
    @IBAction func btnGenerally(_ sender: UIButton) {
        pushToShopDetailsGenerallyVC()
    }
    @IBAction func btnLanguageData(_ sender: UIButton) {
        self.languageBottomVw.backgroundColor = AppColors.appColor.value
        self.pickupBottomVw.backgroundColor = .white
        self.mediaBottomVw.backgroundColor = .white
        self.generallyBottomVw.backgroundColor = .white
        self.btnLanguage.setTitleColor(AppColors.appColor.value, for: .normal)
        if traitCollection.userInterfaceStyle == .dark {
            btnMedia.setTitleColor( .white , for: .normal)
            btnGenrally.setTitleColor( .white , for: .normal)
        } else {
            btnMedia.setTitleColor( .black , for: .normal)
            btnGenrally.setTitleColor( .black , for: .normal)}
        addSubView(storyBoard: "Main", controllerName: "ShopDetailLanguageDataVC")
    }
    @IBAction func btnPickupAddress(_ sender: UIButton) {
        if isGenerallyFilled {
            pushToShopDetailPickUpAdressVC()
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidGenerally.rawValue, comment: ""))
        }
        
    }
    @IBAction func btnMedia(_ sender: Any) {
        if isGenerallyFilled && ispickUpFilled{
            pushToShopDetailMediaVC()
        }else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPickUp.rawValue, comment: ""))
        }
        
    }
}

//MARK: - CONTAINER VIEW
extension ShopDetailsVC{
    func addSubView(storyBoard:String,controllerName:String){
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        let storyBoard = UIStoryboard(name: storyBoard, bundle: nil)
        let showVC = storyBoard.instantiateViewController(withIdentifier: "\(controllerName)")
        showVC.view.frame = CGRect(x: 0, y: 0, width: self.containerView.frame.size.width, height: self.containerView.frame.size.height)
        containerView.addSubview(showVC.view)
        self.addChild(showVC)
    }
}

//MARK: - FUNCTIONS
extension ShopDetailsVC {
    private func setUpUI(view1: UIView,view2: UIView,view3: UIView, view4: UIView,btn1: UIButton,btn2: UIButton,btn3: UIButton) {
        view1.backgroundColor = AppColors.appColor.value
        view2.backgroundColor = .white
        view3.backgroundColor = .white
        view4.backgroundColor = .white
        btn1.setTitleColor(AppColors.appColor.value, for: .normal)
        if traitCollection.userInterfaceStyle == .dark {
            btn2.setTitleColor( .white , for: .normal)
            btn3.setTitleColor( .white , for: .normal)
        } else {
            btn2.setTitleColor( .black , for: .normal)
            btn3.setTitleColor( .black , for: .normal)
        }
    }
    
    private func pushToShopDetailsGenerallyVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        setUpUI(view1: self.generallyBottomVw, view2: self.languageBottomVw, view3: self.pickupBottomVw, view4: self.mediaBottomVw, btn1: self.btnGenrally, btn2: self.btnPickupAdd, btn3: self.btnMedia)
        
        guard let vc = self.storyboard?.instantiateViewController(identifier: "ShopDetailsGenerallyVC")as? ShopDetailsGenerallyVC else {return}
        self.addChild(vc)
        vc.callBack = { [weak self]  shopId in
            self?.shopId = shopId
            self?.isGenerallyFilled = true
            self?.pushToShopDetailPickUpAdressVC()
        }
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    private func pushToShopDetailPickUpAdressVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        setUpUI(view1: self.pickupBottomVw, view2: self.languageBottomVw, view3: self.generallyBottomVw, view4: self.mediaBottomVw, btn1: self.btnPickupAdd, btn2: self.btnMedia, btn3: self.btnGenrally)
        guard let vc = self.storyboard?.instantiateViewController(identifier: "ShopDetailPickUpAdressVC")as? ShopDetailPickUpAdressVC else {return}
        self.addChild(vc)
        vc.shopId = self.shopId
        vc.callBack = { [weak self] in
            self?.ispickUpFilled = true
            self?.pushToShopDetailMediaVC()
        }
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    private func pushToShopDetailMediaVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        setUpUI(view1: self.mediaBottomVw, view2: self.languageBottomVw, view3: self.generallyBottomVw, view4: self.pickupBottomVw, btn1: self.btnMedia, btn2: self.btnPickupAdd, btn3: self.btnGenrally)
        guard let vc = self.storyboard?.instantiateViewController(identifier: "ShopDetailMediaVC")as? ShopDetailMediaVC else {return}
        vc.shopId = self.shopId ?? 0
        vc.callBack = { [weak self] in
            CommonUtilities.shared.showAlertSingleAction(message: NSLocalizedString("Please add your shipping profile first after that continue with adding Tax Category",comment: "")) { okTapped in
                AddProductSingleTon.shared.reset()
                let stryBoard = UIStoryboard(name: "Main", bundle: nil)
                let vc = stryBoard.instantiateViewController(withIdentifier: "CreateShippingProfileVC") as! CreateShippingProfileVC
                self?.navigationController?.pushViewController(vc, animated: true)
            }
        }
        self.addChild(vc)
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
        } else {
            btnSideMenu.tintColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
        } else {
            btnSideMenu.tintColor = .black
        }
    }
}
