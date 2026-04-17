//
//  WishListPersonalVC.swift
//  TapTap
//
//  Created by cql199 on 10/08/22.
//

import UIKit
import SkeletonView
class WishListPersonalVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var btnShops: UIButton!
    @IBOutlet weak var btnProduct: UIButton!
    @IBOutlet weak var viewProduct: UIView!
    @IBOutlet weak var viewShop: UIView!
    @IBOutlet weak var btnBack : UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = FavProductViewModel()
    private var listData = [FavouriteProductModelBody]()
    private var favShopList = [FavShopModelBody]()
    private var isFavShop = false
    private var isAnimation = true
    var isSideMenu = false
    
    //MARK: - LIFER CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - FUNCTION
    func setup(){
        listApiCall()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        if isSideMenu {
            btnBack.setImage(UIImage(named: "Group 364"), for: .normal)
        }
        else {
            btnBack.setImage(UIImage(named: "Path 404"), for: .normal)
        }
        viewProduct.backgroundColor =  .white
        viewShop.backgroundColor = nil
        btnProduct.setTitleColor(AppColors.appColor.value, for: .normal)
    }
    
    //MARK: - ACTIONS
    @IBAction func btnClickableProduct(_ sender: UIButton) {
        viewProduct.backgroundColor =  .white
        viewShop.backgroundColor = nil
    }
    @IBAction func btnClickableShops(_ sender: UIButton) {
        viewProduct.backgroundColor = nil
        viewShop.backgroundColor = .white
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {
        if isSideMenu {
            showSellerMenu()
        }
        else {
            self.navigationController?.popViewController(animated: true)}
    }
    
    @IBAction func btnProductAction(_ sender: UIButton) {
        isFavShop = false
        viewProduct.backgroundColor =  .white
        viewShop.backgroundColor = nil
        btnProduct.setTitleColor(AppColors.appColor.value, for: .normal)
        btnShops.setTitleColor(.white, for: .normal)
        listApiCall()
    }
    @IBAction func btnShopAction(_ sender: UIButton) {
        isFavShop = true
        viewProduct.backgroundColor = nil
        viewShop.backgroundColor = .white
        btnProduct.setTitleColor(.white, for: .normal)
        btnShops.setTitleColor(AppColors.appColor.value, for: .normal)
        favShop()
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension WishListPersonalVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 4
        }
        else {
            if isFavShop ==  false {
                return listData.count
            }
            else {
                return favShopList.count
            }
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if  isFavShop ==  false {
            let cell = self.tblVw.dequeueReusableCell(withIdentifier: "WishListPersonalTVC") as! WishListPersonalTVC
            
            //Set animation
            if isAnimation {
                cell.imgProduct.showAnimatedGradientSkeleton()
                cell.lblPrice.showAnimatedGradientSkeleton()
                cell.lblBrandName.showAnimatedGradientSkeleton()
                cell.productNumberLbl.showAnimatedGradientSkeleton()
                cell.btnLike.showAnimatedGradientSkeleton()
            }
            else {
                //Remove aninmation
                cell.imgProduct.hideSkeleton()
                cell.lblPrice.hideSkeleton()
                cell.lblBrandName.hideSkeleton()
                cell.productNumberLbl.hideSkeleton()
                cell.btnLike.hideSkeleton()
                //--- set data
                cell.lblBrandName.isHidden = false
                cell.lblPrice.isHidden  = false
                
                if let productName = listData[indexPath.row].product?.name {
                    tranlateText(text: productName, label: cell.productNumberLbl)
                    
                }
                if let prouductImage = listData[indexPath.row].product?.image {
                    cell.imgProduct.imageLoad2(imageUrl: prouductImage)
                }
                if let brandName = listData[indexPath.row].product?.brandName {
                    tranlateText(text: "\(NSLocalizedString("Brand name:", comment: "")) \(brandName)", label: cell.lblBrandName)
                   
                }
                if let price = listData[indexPath.row].product?.mrp {
                    tranlateText(text: "$\(NSLocalizedString("Price:", comment: "")) \(price)", label: cell.lblPrice)
                }
            }
            return cell
        }
        else {
            let cell = self.tblVw.dequeueReusableCell(withIdentifier: "WishListPersonalShopTVC") as! WishListPersonalShopTVC
            if let shopName = favShopList[indexPath.row].shop?.name {
                tranlateText(text: shopName, label: cell.lblShopName)

            }
            if let shopimage = favShopList[indexPath.row].shop?.bannerImage {
                cell.shopImage.imageLoad2(imageUrl: shopimage)
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if isFavShop ==  false {
            let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "ProductDetailsVC") as? ProductDetailsVC, let productId = listData[indexPath.row].productID else { return }
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
        }else {
            if  let vendorID = favShopList[indexPath.row].shop?.id {
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = stry.instantiateViewController(withIdentifier: "VendorShopDetailsVC") as? VendorShopDetailsVC else { return }
                vc.vendorId = vendorID
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    
}

extension WishListPersonalVC {
    func tranlateText(text: String,label: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { tranlatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    label.text = tranlatedText
                }else {
                    label.text = text
                }
            }
        }
    }
}

//MARK: - API'S
extension WishListPersonalVC {
    private func listApiCall(){
        self.listData.removeAll()
        viewModel.getFavProductListApi { data in
            self.isAnimation = false
            self.listData = data ?? [FavouriteProductModelBody]()
            if self.listData.count == 0 {
                self.tblVw.setEmptyMessage(NSLocalizedString("No product in whishlist", comment: ""),messageColor: .white)
            }else {
                self.tblVw.backgroundView = nil
            }
            self.tblVw.reloadData()
        }
    }
    
    private func favShop(){
        self.listData.removeAll()
        viewModel.getFavShopListApi { data in
            self.isAnimation = false
            self.favShopList = data ?? [FavShopModelBody]()
            if self.favShopList.count == 0 {
                self.tblVw.setEmptyMessage(NSLocalizedString("No shop in wishlist", comment: ""),messageColor: .white)
            }else {
                self.tblVw.backgroundView = nil
            }
            self.tblVw.reloadData()
        }
    }
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            btnBack.tintColor = .white
        } else {
            btnBack.tintColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnBack.tintColor = .white
        } else {
            btnBack.tintColor = .black
        }
    }
}
