//
//  SalesProductListingVC.swift
//  TapTap
//
//  Created by cql199 on 24/08/22.
//

import UIKit
import SkeletonView
class SalesProductListingVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var lblShopName: UILabel!
    @IBOutlet weak var collectionViewList: UICollectionView!
    @IBOutlet weak var imgShop: UIImageView!
    @IBOutlet weak var lblShopContactNumber: UILabel!
    @IBOutlet weak var bacViewShop: UIView!
    @IBOutlet weak var totalProductCount: UILabel!
    
    //MARK: - VARIABLES
    private var indexx = Int()
    private var viewModel = GetallShopDetailsAndProductViewModel()
    private var listData =  ShopDetailModelBody()
    var vID = Int()
    private var wishListModel = FavProductViewModel()
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        getApiCall()
    }
}

//MARK: - COLLECTIONVIEW DELEGATE DATASOURCE FLOWLAYOUT
extension SalesProductListingVC : UICollectionViewDelegate , UICollectionViewDataSource ,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isAnimation {
            return 3
        }
        else {
            return listData.product?.count ?? 0
        }}
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionViewList.dequeueReusableCell(withReuseIdentifier: "SalePersonCVCList", for: indexPath) as! SalePersonCVCList
        
        //set Animation
        if isAnimation {
            rootView.isUserInteractionEnabled = false
            cell.backview.showAnimatedGradientSkeleton()
            cell.imgView.showAnimatedGradientSkeleton()
            cell.btnWishList.showAnimatedGradientSkeleton()
            cell.lblProductName.showAnimatedGradientSkeleton()
            cell.lblProductPrice.showAnimatedGradientSkeleton()
            bacViewShop.showAnimatedGradientSkeleton()
            imgShop.showAnimatedGradientSkeleton()
            lblShopName.showAnimatedGradientSkeleton()
            lblShopContactNumber.showAnimatedGradientSkeleton()
        }
        else {
            rootView.isUserInteractionEnabled = true
            cell.backview.hideSkeleton()
            cell.imgView.hideSkeleton()
            cell.btnWishList.hideSkeleton()
            cell.lblProductName.hideSkeleton()
            cell.lblProductPrice.hideSkeleton()
            bacViewShop.hideSkeleton()
            imgShop.hideSkeleton()
            lblShopName.hideSkeleton()
            lblShopContactNumber.hideSkeleton()
        }
        
        //set data
        if let shopName = self.listData.shopDetail?.name {
            self.lblShopName.text = shopName
        }
        if let productImage =  self.listData.product?[indexPath.row].image {
            cell.imgView.imageLoad2(imageUrl:productImage)
        }
        if let price = self.listData.product?[indexPath.row].mrp {
            cell.lblProductPrice.text = "$ \(price)"
        }
        if let prodcutName = self.listData.product?[indexPath.row].name {
            cell.lblProductName.text = prodcutName
        }
        
        //set action
        cell.callBack = {
            let id = self.listData.product?[indexPath.row].id
            self.wishListApi(productId: id ?? 0)
        }
        //set is fav or not
        if  listData.product?[indexPath.row].isFav == 1 {
            cell.btnWishList.setImage(UIImage(named: "heart (5)"),for: .normal)
        }
        else {
            cell.btnWishList.setImage((UIImage(named: "Path 341")),for: .normal)
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        indexx = indexPath.row
        collectionView.reloadData()
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: CGFloat((collectionViewList.frame.size.width / 2)), height: CGFloat(220))
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}

//MARK: - API'S
extension SalesProductListingVC {
    private func getApiCall(){
        collectionViewList.delegate = self
        collectionViewList.dataSource = self
        viewModel.getShopDelail(vendorId: publicVernderID) { data in
            self.isAnimation = false
            self.listData = data ?? ShopDetailModelBody()
            self.lblShopContactNumber.text  = self.listData.shopDetail?.phoneNumber ?? ""
            self.imgShop.imageLoad2(imageUrl: self.listData.shopDetail?.logo ?? "")
            self.totalProductCount.text = "\(self.listData.product?.count ?? 0)"
            self.collectionViewList.reloadData()
        }
    }
    
    //WishList api
    private func wishListApi(productId : Int){
        wishListModel.addToFavApi(productId: productId) {
            print("")
            self.getApiCall()
        }
    }
}
