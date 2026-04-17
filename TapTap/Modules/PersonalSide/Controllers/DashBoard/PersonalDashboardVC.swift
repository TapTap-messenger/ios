//
//  PersonalDashboardVC.swift
//  TapTap
//
//  Created by cql199 on 18/08/22.
//

import UIKit
import SkeletonView
class PersonalDashboardVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblProductName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewNoOrderFound: UIView!
    @IBOutlet weak var btnFav: UIButton!
    @IBOutlet weak var lblVolumeDs: UILabel!
    @IBOutlet weak var btnManageAdress: UIButton!
    @IBOutlet weak var menuBtnIcon: UIButton!
    @IBOutlet weak var viewCredits: UIView!
    @IBOutlet weak var view2nd: UIView!
    @IBOutlet weak var view3rd: UIView!
    @IBOutlet weak var lblTotalCredits: UILabel!
    @IBOutlet weak var lblTodayTakern: UILabel!
    @IBOutlet weak var lblOrderNo: UILabel!
    @IBOutlet weak var lblOrderDate: UILabel!
    @IBOutlet weak var lblOrderUserName: UILabel!
    @IBOutlet weak var lblOrderPrice: UILabel!
    //MARK: - VARIABLES
    lazy var getProfileData = AuthViewModel()
    lazy var viewModel =  UserOfferListModel()
    lazy var viewModelLastOrder = OrderListingViewModel()
    private var listDataOrder =  [OrderListingModelBody]()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        self.tabBarController?.tabBar.isHidden = false
       
        getWalletData()
        listApiCall()
        lastOrderApiCall()
        setupStart()
        lightGray()
    }
    
    //MARK: - FUNCTION
    private func setupStart(){
        rootView.isUserInteractionEnabled = false
       // btnFav.showAnimatedGradientSkeleton()
        btnManageAdress.showAnimatedGradientSkeleton()
        //        lnlCredits.showAnimatedGradientSkeleton()
        imgProduct.showAnimatedGradientSkeleton()
        lblProductName.showAnimatedGradientSkeleton()
        lblPrice.showAnimatedGradientSkeleton()
        lblVolumeDs.showAnimatedGradientSkeleton()
    }
    private func setupEndAnimation(){
        rootView.isUserInteractionEnabled = true
      //  btnFav.hideSkeleton()
        btnManageAdress.hideSkeleton()
        //        lnlCredits.hideSkeleton()
        imgProduct.hideSkeleton()
        lblProductName.hideSkeleton()
        lblPrice.hideSkeleton()
        lblVolumeDs.hideSkeleton()
    }
    
    private func getWalletData(){
        getProfileData.getOtherProfile(id: Store.userDetails?.id ?? 0) { resp in
            self.lblTotalCredits.text = "$ \(resp?.userDetail?.wallet ?? 0)"
            self.lblTodayTakern.text = "$ \(resp?.userDetail?.takenToday ?? 0)"
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnGoHome(_ sender: UIButton) {
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let vc = storyBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnViewAllLatestOrders(_ sender: UIButton) {
//        let vc = self.storyboard?.instantiateViewController(withIdentifier: "OffersPersonalVC") as! OffersPersonalVC
//        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnViewAllLastOrder(_ sender: UIButton) {
//        if let orderId = self.listDataOrder.first?.id {
//            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ProductListPersonalVC") as! ProductListPersonalVC
//            vc.orderId = orderId
//            self.navigationController?.pushViewController(vc, animated: false)
//        }
    
    }
    @IBAction func sideMenu(_ sender: UIButton) {
        showSellerMenu()
    }
    @IBAction func btnFavProducts(_ sender: UIButton) {
  
//        let vc = self.storyboard?.instantiateViewController(withIdentifier: "WishListPersonalVC") as! WishListPersonalVC
//        vc.isSideMenu = true
//        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnManageAddress(_ sender: UIButton) {
//        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ManageAddressVC") as! ManageAddressVC
//        self.navigationController?.pushViewController(vc, animated: false)
    }
}



//MARK: - API'S
extension PersonalDashboardVC {
    private func listApiCall(){
        viewModel.userOfferListApi { data in
            self.setupEndAnimation()

            if (data?.count ?? 0) > 0 {
                self.view3rd.isHidden = false
                self.imgProduct.imageLoad2(imageUrl: data?[0].image ?? "")
                self.lblPrice.text = "$ \(data?[0].mrp ?? "")"
              //  self.lblProductName.text = self.dataList[0].name
                self.translateText(text: data?[0].name ?? "", lable: self.lblProductName)
            } else {
                self.view3rd.isHidden = true
            }
        }
    }
    
    private func lastOrderApiCall() {
        
        viewModelLastOrder.orderListingApi(dateFrom: 0, dateTo: 0,showLoader: true,pageNumber: 1,totalItemPerPage: 15,isLoading: false) { data in
            self.setupEndAnimation()
            self.lblOrderNo.text = "\(NSLocalizedString("Order Number:",comment: "")) \(data?.first?.orderNo ?? "")"
            self.lblOrderDate.text = data?.first?.deliveryDate ?? ""
            self.translateText(text: data?.first?.orderItems?.first?.vendorName ?? "", lable: self.lblOrderUserName)
         //   self.lblOrderUserName.text  = " \(data?.first?.orderItems?.first?.vendorName ?? "")"
            self.lblOrderPrice.text = "$\(data?.first?.netAmount ?? "")"
            self.listDataOrder.removeAll()
            self.listDataOrder = data ?? [OrderListingModelBody]()
            if self.listDataOrder.count == 0 {
                self.viewNoOrderFound.isHidden = false
            }
            else {
                self.viewNoOrderFound.isHidden = true
            }
        }
    }
    
    func lightGray(){
        if traitCollection.userInterfaceStyle == .dark {
            menuBtnIcon.tintColor = .white
            viewCredits.backgroundColor = .black
            view2nd.backgroundColor = .black
            view3rd.backgroundColor = .black
        } else {
            menuBtnIcon.tintColor = .black
            viewCredits.backgroundColor = .lightGray.withAlphaComponent(0.2)
            view2nd.backgroundColor = .lightGray.withAlphaComponent(0.2)
            view3rd.backgroundColor = .lightGray.withAlphaComponent(0.2)
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            menuBtnIcon.tintColor = .white
            viewCredits.backgroundColor = .black
            view2nd.backgroundColor = .black
            view3rd.backgroundColor = .black
        } else {
            menuBtnIcon.tintColor = .black
            viewCredits.backgroundColor = .lightGray.withAlphaComponent(0.2)
            view2nd.backgroundColor = .lightGray.withAlphaComponent(0.2)
            view3rd.backgroundColor = .lightGray.withAlphaComponent(0.2)
        }
    }
}
extension PersonalDashboardVC {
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
