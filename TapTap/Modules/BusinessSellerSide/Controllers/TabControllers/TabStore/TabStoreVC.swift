//
//  TabStoreVC.swift
//  TapTap
//
//  Created by cql136 on 04/08/22.
//

import UIKit
import SkeletonView

class TabStoreVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var productButtonCollectionView: UICollectionView!
    @IBOutlet weak var productListingCollectionView: UICollectionView!
    @IBOutlet weak var btnFiltter: UIButton!
    
    //MARK: - VARIABLES
    var arryarButtonNames = [String]()
    var indexx = Int()
    private var listViewModel = GetProductListingViewModel()
    private var wishListModel = FavProductViewModel()
    private var listData : [GetProductListingModelBody?] = []
    private var refreshControl = UIRefreshControl()
    private var f = UserSelectCategoryModel()
    private var fList = SelectCatListBody()
    private var ids = 0
    private var rating = ""
    private var price = ""
    private var catId = ""
    private var anim = true
    private var hightType = 1
//    private var lottieAnimation = AnimationView()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - FUCNTION
    private func setup(){
        productButtonCollectionView.delegate = self
        productButtonCollectionView.dataSource = self
        listApiCall()
        filterListApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnWishList(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "WishListPersonalVC") as! WishListPersonalVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnHeart(_ sender: UIButton) {
        
    }
    @IBAction func btnFilterAction(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "FilterVC") as! FilterVC
        vc.modalPresentationStyle = .overFullScreen
        vc.callBackPrice = { data in
            self.price = data
        }
        vc.callBackStarValue = { data in
            self.rating = data
        }
        vc.callBackApply = {
            self.filterListwithParm()
            self.dismiss(animated: true)
        }
        self.navigationController?.present(vc, animated: true)
    }
    
    //MARK: - FUNCTION
    // Implement the refreshData function to handle the refresh action
    @objc func refreshData() {
        // Perform your data fetching or reloading here
        // This is where you would typically fetch new data or reload your collection view
        listApiCall()
        // When the data fetch is complete, end refreshing
        refreshControl.endRefreshing()
    }
}

//MARK: - C0L VIEW DELEGATE DATASOURCE
extension TabStoreVC: UICollectionViewDelegate , UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == productListingCollectionView {
            if anim {return 1 }
            else {
               
                return listData.count
            }
        }
        else {
            return fList.selected?.count ?? 0
        }
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == productListingCollectionView {
            let cell = productListingCollectionView.dequeueReusableCell(withReuseIdentifier: "TabStoreProductListingCVC", for: indexPath) as!  TabStoreProductListingCVC
              

            if anim {
//                self.rootView.isUserInteractionEnabled = false
                cell.productImg.showAnimatedGradientSkeleton()
                cell.productNameLbl.showAnimatedGradientSkeleton()
                cell.lblRed.showAnimatedGradientSkeleton()
                cell.lblMrpMax.showAnimatedGradientSkeleton()
                cell.lblPrice.showAnimatedGradientSkeleton()
                return cell
            }
            else {
                if traitCollection.userInterfaceStyle == .dark {
                    cell.lblPrice.textColor = .black
                } else {
                    btnFiltter.tintColor = .black
                }
//                self.rootView.isUserInteractionEnabled = true
                cell.productImg.hideSkeleton()
                cell.productNameLbl.hideSkeleton()
                cell.lblRed.hideSkeleton()
                cell.lblMrpMax.hideSkeleton()
                cell.lblPrice.hideSkeleton()

                //wish list api hit
                cell.callBackWishList = {
//                    self.anim = true
//                    self.productListingCollectionView.reloadData()
//                    self.rootView.isUserInteractionEnabled = false
                    self.wishListApi(productId: self.listData[indexPath.row]?.id ?? 0)
                }
                
                //set is fav or not
                if listData[indexPath.row]?.isFav == 1 {
                    cell.btnWishLis.setImage(UIImage(named: "heart (5)"), for: .normal)
                }else {
                    cell.btnWishLis.setImage(UIImage(named: "Path 341"), for: .normal)
                }
                
                //Set list data
                if let productName = listData[indexPath.row]?.name
                {
                    cell.productNameLbl.text = productName
                }
                if let productImage = listData[indexPath.row]?.image
                {
                    cell.productImg.imageLoad2(imageUrl: productImage)
                }
                
                //check volumeDiscount
                if let volumeDiscount  = listData[indexPath.row]?.volumeDiscount {
                    
                    //discount not available
                    if volumeDiscount == "" {
                        cell.lblVolumeDisEndDate.isHidden = true
                        cell.viewCut.isHidden = true
                        cell.lblMrpMax.isHidden = true
                        cell.lblRed.isHidden = true
                        if let productPrice = listData[indexPath.row]?.mrp
                        {
                            cell.lblPrice.text = "$\(productPrice)"
                        }
                    }
                    
                    //discount available
                    else {
                        cell.lblVolumeDisEndDate.isHidden = false
                        cell.lblRed.isHidden = false
                        cell.viewCut.isHidden = false
                        cell.lblMrpMax.isHidden = false
                        if let productPrice = listData[indexPath.row]?.mrp
                        {
                            cell.lblMrpMax.text = "$\(productPrice)"
                        }
                        if let discount = listData[indexPath.row]?.volumeDiscount {
                            cell.lblRed.text = "($\(discount) Volume Dis.)"
                        }
                        if let netAmount = listData[indexPath.row]?.netamount {
                            cell.lblPrice.text = "$\(netAmount)"
                        }
                     
                        //time stamp
                        let timestamp = TimeInterval(listData[indexPath.row]?.volumeDiscountendDate ?? 0)
                        let date = Date(timeIntervalSince1970: timestamp)
                        
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "dd / MMM / yyyy" // You can change the format to your desired one
                        let formattedDate = dateFormatter.string(from: date)
                        cell.lblVolumeDisEndDate.text = formattedDate
                        print(formattedDate)
                    }
                }
                //set percentage offer
                if let percentage  = listData[indexPath.row]?.specialOffer {
                    if percentage == "" {
                        cell.lblpercentage.isHidden = true
                    }
                    else {
                        cell.lblpercentage.isHidden = false
                        cell.lblpercentage.text = "\(percentage) % Special offer"
                    }
                }
                return cell
            }
        }
        else {
            let cell = productButtonCollectionView.dequeueReusableCell(withReuseIdentifier: "TabStoreButtonCVC", for: indexPath) as! TabStoreButtonCVC
            
            //set data
            cell.lblProductsName.text =   self.fList.selected?[indexPath.row].name

            if indexPath.row == self.indexx {
                cell.lblProductsName.textColor = #colorLiteral(red: 0.9641875625, green: 0.4794561863, blue: 0.04526730627, alpha: 1)
                cell.backView.layer.borderColor = #colorLiteral(red: 0.9641875625, green: 0.4794561863, blue: 0.04526730627, alpha: 1)
                ids = self.fList.selected?[indexPath.row].id ?? 0
            }
            else {
                cell.lblProductsName.textColor = .lightGray
                cell.backView.layer.borderColor = UIColor.lightGray.cgColor
            }
            return cell
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let coll = productListingCollectionView.bounds.width

        return CGSize(width: coll/2-5, height: 262)
       
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.productListingCollectionView {
            //   List cell
            if let id = listData[indexPath.row]?.id {
                let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                let vc = storyBoard.instantiateViewController(withIdentifier: "AddToBasketVC") as! AddToBasketVC
                vc.detailID = id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
        } else {
//            Category cell
            indexx = indexPath.row
            ids =   self.fList.selected?[indexPath.row].id ?? 0
            listApiCall()
            productButtonCollectionView.reloadData()}
    }
}

//MARK: - API
extension TabStoreVC {
    //WishList api
    private func wishListApi(productId : Int){
        wishListModel.addToFavApi(productId: productId) {
            self.listData.removeAll()
//            self.rootView.isUserInteractionEnabled = true
            self.listApiCall()
        }
    }
    
    //this api for category list on top of list
    private func filterListApiCall(){
        f.checkSelectCatHome { data in
            self.anim = false
            self.fList = data ?? SelectCatListBody()
            self.productButtonCollectionView.reloadData()
        }
    }
    
    //List product api
    private func listApiCall() {
        self.listData.removeAll()
    
        productListingCollectionView.delegate = self
        productListingCollectionView.dataSource = self

        listViewModel.getProductListApi(subCategoryId: ids) { data in
            self.anim = false
            self.listData = data ?? [GetProductListingModelBody?]()
            if self.listData.count == 0 {
                self.productListingCollectionView.setNoDataMessage(NSLocalizedString("No product found",comment: ""), txtColor: .white)
            }
            else {
                self.productListingCollectionView.backgroundView = nil
            }
            print(self.listData.count)
      
            self.productListingCollectionView.reloadData()
        }}
        
    // list api with all params for filter
    private func filterListwithParm(){
        self.listData.removeAll()
        productListingCollectionView.delegate = self
        productListingCollectionView.dataSource = self
        listViewModel.getProductListWithParamApi(categoryId: catId, rating: rating, price: price) { data in
//            self.anim = false
            self.listData = data ?? [GetProductListingModelBody?]()
            print(self.listData.count)
            
            if self.listData.count == 0 {
                self.productListingCollectionView.setNoDataMessage(NSLocalizedString("No product found",comment: ""), txtColor: .white)
            }
            else {
                self.productListingCollectionView.backgroundView = nil
            }
            
            self.productListingCollectionView.reloadData()
        }
    }
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
          btnFiltter.tintColor = .white
        } else {
            btnFiltter.tintColor = .black
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnFiltter.tintColor = .white
        } else {
            btnFiltter.tintColor = .black
        }
    }
}
