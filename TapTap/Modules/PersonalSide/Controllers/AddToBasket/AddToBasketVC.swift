//
//  AddToBasketVC.swift
//  TapTap
//
//  Created by cql199 on 09/08/22.
//

import UIKit
import Foundation
import SkeletonView

class AddToBasketVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var lblstaticHomepage: UILabel!
    @IBOutlet weak var lblPickUp: UILabel!
    @IBOutlet weak var lblproductType: UILabel!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblSalePersonName: UILabel!
    @IBOutlet weak var lblProductPrice: UILabel!
    @IBOutlet weak var lblProductRating: UILabel!
    @IBOutlet weak var btnHeaderPeroductName: UILabel!
    @IBOutlet weak var lblPorductCategoryHeader: UILabel!
    @IBOutlet weak var lblHeaderProductPrice: UILabel!
    @IBOutlet weak var lblHeaderProductName: UILabel!
    @IBOutlet weak var ratingView: UIView!
    @IBOutlet weak var shopGuidekinesView: UIView!
    @IBOutlet weak var btnDescriptions: UIButton!
    @IBOutlet weak var discripitonView: UIView!
    @IBOutlet weak var shopGuidelineBtn: UIButton!
    @IBOutlet weak var lblDiscripiton: UILabel!
    @IBOutlet weak var btnRating: UIButton!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var viewDiscount: UIView!
    @IBOutlet weak var lblMaxPrice: UILabel!
    @IBOutlet weak var volumeDisConstant: NSLayoutConstraint!
    @IBOutlet weak var btnAddToshopping: UIButton!
    @IBOutlet weak var lblVolumeDiscount: UILabel!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - VARIABLES
    var tabBAr = TabBarVC()
    private var detailViewModel = ProductDetailsOrListViewModel()
    private var listData : ProductDetailsModelBody?
    private var viewModel = CartItemsViewModel()
    var detailID = Int()
    var venderID = Int()
    private var countryName = String()
    //    private var anim = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        onAnim()
        setDarkModelayout()
        if traitCollection.userInterfaceStyle == .dark {
            btnDescriptions.setTitleColor( .white , for: .normal)
        } else {
            btnDescriptions.setTitleColor( .black , for: .normal)
        }
    }
    
    //MARK: - FUNCTION
    private func onAnim(){
        rootView.isUserInteractionEnabled = false
        imgProduct.showAnimatedGradientSkeleton()
        lblstaticHomepage.showAnimatedGradientSkeleton()
        lblPorductCategoryHeader.showAnimatedGradientSkeleton()
        lblVolumeDiscount.showAnimatedGradientSkeleton()
        lblSalePersonName.showAnimatedGradientSkeleton()
        lblproductType.showAnimatedGradientSkeleton()
        lblproductType.showAnimatedGradientSkeleton()
        lblPickUp.showAnimatedGradientSkeleton()
        btnAddToshopping.showAnimatedGradientSkeleton()
    }
    private func offAnim(){
        rootView.isUserInteractionEnabled = true
        imgProduct.hideSkeleton()
        lblstaticHomepage.hideSkeleton()
        lblPorductCategoryHeader.hideSkeleton()
        lblVolumeDiscount.hideSkeleton()
        lblSalePersonName.hideSkeleton()
        lblproductType.hideSkeleton()
        lblproductType.hideSkeleton()
        lblPickUp.hideSkeleton()
        btnAddToshopping.hideSkeleton()
    }
    
    func setup(){
        let locale = Locale.current
        if let country = locale.regionCode, let countryName = locale.localizedString(forRegionCode: country) {
            print("Country Code: \(country)")
            print("Country Name: \(countryName)")
            self.countryName = countryName
        } else {
            print("Unable to determine country name.")
        }
        detailApiCall(id: detailID)
        shopGuidekinesView.isHidden = true
        ratingView.isHidden = true
        discripitonView.isHidden = false
        btnDescriptions.setTitleColor( .black , for: .normal)
        btnRating.setTitleColor( .lightGray , for: .normal)
        shopGuidelineBtn.setTitleColor( .lightGray , for: .normal)
    }
    
    //MARK: - ACTION
    @IBAction func btnShare3(_ sender: UIButton) {
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ShareProductVC") as! ShareProductVC
        vc.productId = self.listData?.id ?? 0
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnShare1(_ sender: UIButton) {
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ShareProductVC") as! ShareProductVC
        vc.hidesBottomBarWhenPushed = true
        vc.productId = self.listData?.id ?? 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnShare2(_ sender: UIButton) {
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ShareProductVC") as! ShareProductVC
        vc.hidesBottomBarWhenPushed = true
        vc.productId = self.listData?.id ?? 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnSalesPerson(_ sender: UIButton) {
        //let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard?.instantiateViewController(withIdentifier: "SalesPersonVC") as! SalesPersonVC
        publicVernderID =  self.venderID
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAddToBasket(_ sender: UIButton) {
        postProductToCartApiCall()
    }
    
    @IBAction func btnDescriptions(_ sender: UIButton) {
        shopGuidekinesView.isHidden = true
        ratingView.isHidden = true
        discripitonView.isHidden = false
        if traitCollection.userInterfaceStyle == .dark {
            btnDescriptions.setTitleColor( .white , for: .normal)
        } else {
            btnDescriptions.setTitleColor( .black , for: .normal)
        }
        //btnDescriptions.setTitleColor( .black , for: .normal)
        btnRating.setTitleColor( .lightGray , for: .normal)
        shopGuidelineBtn.setTitleColor( .lightGray , for: .normal)
    }
    
    @IBAction func shopGuidelineBtn(_ sender: UIButton) {
        shopGuidekinesView.isHidden = false
        ratingView.isHidden = true
        discripitonView.isHidden = true
        btnDescriptions.tintColor = .lightGray
        btnDescriptions.setTitleColor( .lightGray , for: .normal)
        btnRating.setTitleColor( .lightGray , for: .normal)
        if traitCollection.userInterfaceStyle == .dark {
            shopGuidelineBtn.setTitleColor( .white , for: .normal)
        } else {
            shopGuidelineBtn.setTitleColor( .black , for: .normal)
        }
        //shopGuidelineBtn.setTitleColor( .black , for: .normal)
    }
    @IBAction func btnRating(_ sender: UIButton) {
        shopGuidekinesView.isHidden = true
        ratingView.isHidden = false
        discripitonView.isHidden = true
        btnDescriptions.setTitleColor( .lightGray , for: .normal)
        if traitCollection.userInterfaceStyle == .dark {
            btnRating.setTitleColor( .white , for: .normal)
        } else {
            btnRating.setTitleColor( .black , for: .normal)
        }
        //btnRating.setTitleColor( .black , for: .normal)
        shopGuidelineBtn.setTitleColor( .lightGray , for: .normal)
    }
}

//MARK: - API'S
extension AddToBasketVC {
    private func detailApiCall(id:Int){
        self.lblProductPrice.isHidden = false
        self.lblProductPrice.textColor = .white
        detailViewModel.getProductDetailApi(id: id) { data in
            self.offAnim()
            self.listData = data
            //setData
            if let discount = self.listData?.volumeDiscount{
                if discount == "" {
                    self.lblMaxPrice.isHidden = true
                    self.viewDiscount.isHidden = true
                    self.lblVolumeDiscount.isHidden = true
                    self.volumeDisConstant.constant = 0
                    if let netamount = self.listData?.netamount {
                        self.lblProductPrice.text = "$\(netamount)"
                        self.lblHeaderProductPrice.text = "$\(netamount)"}
                }
                else {
                    self.lblMaxPrice.isHidden = false
                    self.viewDiscount.isHidden = false
                    self.lblVolumeDiscount.isHidden = false
                    self.volumeDisConstant.constant = 14
                    if let mrp = self.listData?.mrp {
                        let attributedText = NSAttributedString(
                            string: "$\(mrp)",
                            attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
                        )
                        
                        self.lblMaxPrice.attributedText = attributedText
                    }
                    if let volumeDiscount = self.listData?.volumeDiscount {
                        self.lblVolumeDiscount.text = "$\(volumeDiscount) Volume diss."
                    }
                    if let netamount = self.listData?.netamount {
                        
                        self.lblProductPrice.text = "$\(netamount)"
                        self.lblHeaderProductPrice.text = "$\(netamount)"
                    }
                }
            }
            
            if let imageProduct = self.listData?.image {
                self.imgProduct.imageLoad2(imageUrl: imageProduct)
            }
            if let productName = self.listData?.name {
                self.lblHeaderProductName.text = productName
                self.btnHeaderPeroductName.text = productName
                //            btnHeaderPeroductName.setTitle(productName, for: .normal)
            }
            if let salePersionName = self.listData?.sellerName {
                self.lblSalePersonName.text = "SALESPERSON: \(salePersionName)"
            }
            if let discipiton = self.listData?.description {
                self.lblDiscripiton.text = discipiton
            }
            if let address = self.listData?.address?.state {
                self.lblAddress.text = address
            }
            if let vender = self.listData?.vendorID {
                self.venderID = vender
            }
            if let productType = self.listData?.productType {
                if productType == 1 {
                    self.lblproductType.text = "Product type: Delivery"
                }
                else if productType == 2 {
                    self.lblproductType.text = "Product type: Digital"
                }
                else {
                    self.lblproductType.text = "Product type: \(productType)"
                }
                
            }
            publicVernderID = self.listData?.vendorID ?? 0
        }
    }
    
    //post to cart
    private func postProductToCartApiCall(){
        
        
        
//        viewModel.addCartItemApi(productId: detailID, country:  self.countryName, qty: 1) {
//            _ = self.tabBarController?.selectedIndex = 2
//        }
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
