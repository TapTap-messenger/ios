//
//  VendorShopDetailsVC.swift
//  TapTap
//
//  Created by cqlm2 on 24/04/24.
//

import UIKit

class VendorShopDetailsVC: UIViewController {
    @IBOutlet weak var homePageBtn: UIButton!
    @IBOutlet weak var shopRatingBtn: UIButton!
    @IBOutlet weak var shopContactBtn: UIButton!
    @IBOutlet weak var homePageVw: UIView!
    @IBOutlet weak var shopRatingVw: UIView!
    @IBOutlet weak var shopContactVw: UIView!
    @IBOutlet weak var categoryCollVw: UICollectionView!
    @IBOutlet weak var productsCollVw: UICollectionView!
    @IBOutlet weak var shopImageVw: UIImageView!
    @IBOutlet weak var UserImageVw: UIImageView!
    @IBOutlet weak var fiveStarVw: UIProgressView!
    @IBOutlet weak var fourStarVw: UIProgressView!
    @IBOutlet weak var threeStarVw: UIProgressView!
    @IBOutlet weak var twoStarVw: UIProgressView!
    @IBOutlet weak var oneStarVw: UIProgressView!
    @IBOutlet weak var ratingStarLbl: UILabel!
    @IBOutlet weak var ratingRecoLbl: UILabel!
    @IBOutlet weak var ratingCountLbl: UILabel!
    @IBOutlet weak var totalReviewCount: UILabel!
    @IBOutlet weak var shopAddresslbl: UILabel!
    @IBOutlet weak var shopContactlbl: UILabel!
    @IBOutlet weak var btnMsgToSeller: UIButton!
    var vendorId: Int?
    var selectedIndex = -1
    var catBody: [SelectedCategory]?
    var productBody: [ProductDetaiBody]?
    var shopDetailBody: ShopDetailModelBody?
    weak var viewModel: GetallShopDetailsAndProductViewModel? {
        return GetallShopDetailsAndProductViewModel()
    }
    weak var catListVM: UserSelectCategoryModel?{
        return UserSelectCategoryModel()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        self.btnMsgToSeller.isHidden = vendorId == Store.userDetails?.id ? true : false
        registerXibs()
        setupShowData()
        showCatList()
    }
    @IBAction func btnBackTapped(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnShopHomePage(_ sender: UIButton) {
        setButtonUI(btn1: homePageBtn, btn2: shopRatingBtn, btn3: shopContactBtn,view1: homePageVw,view2: shopRatingVw,view3: shopContactVw)
    }
    @IBAction func btnShopRating(_ sender: UIButton) {
        getShopRating {
            self.setButtonUI(btn1: self.shopRatingBtn, btn2: self.homePageBtn, btn3: self.shopContactBtn,view1: self.shopRatingVw,view2: self.homePageVw,view3: self.shopContactVw)
        }
        
    }
    @IBAction func btnShopContact(_ sender: UIButton) {
        setButtonUI(btn1: shopContactBtn, btn2: shopRatingBtn, btn3: homePageBtn,view1: shopContactVw,view2: shopRatingVw,view3: homePageVw)
    }
    
    
    @IBAction func btnWriteReview(_ sender: UIButton) {
        if let shopId =  shopDetailBody?.shopDetail?.id {
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "GiveRatingVC") as? GiveRatingVC else  { return }
            vc.shopIdInt = shopId
            vc.modalPresentationStyle = .overFullScreen
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    @IBAction func btnContactSeller(_ sender: UIButton) {
        if let vendorID = self.vendorId {
            if self.shopDetailBody?.shopDetail?.friendshipStatus == 2 { //-> Already friend
                let stry = UIStoryboard(name: "Main", bundle: nil)
                guard let vc = stry.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }
                vc.otherUserID = String(vendorID)
                vc.userName = "\(self.shopDetailBody?.shopDetail?.firstName ?? "") \(self.shopDetailBody?.shopDetail?.lastName ?? "")"
                vc.userImage = (userImageURL)+(self.shopDetailBody?.shopDetail?.userImage ?? "")
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            } else { //-> Not friend 
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = stry.instantiateViewController(withIdentifier: "SendMsgReqPopUpVC") as? SendMsgReqPopUpVC else { return }
                vc.user2Id = vendorID
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overCurrentContext
                self.navigationController?.present(vc, animated: true)
            }
            
        }
    }
    
}
extension VendorShopDetailsVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView {
        case categoryCollVw : return self.catBody?.count ?? 0
        case productsCollVw: return self.productBody?.count ?? 0
        default: return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView {
        case categoryCollVw :
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AllCategoryCVC", for: indexPath) as? AllCategoryCVC else { return UICollectionViewCell() }
            cell.shopCatListing =  self.catBody?[indexPath.row]
            cell.bgView.backgroundColor = self.selectedIndex == indexPath.row ? AppColors.appColor.value : .clear
            return cell
        case productsCollVw :
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MarketPlaceOfferCVC", for: indexPath) as? MarketPlaceOfferCVC else { return UICollectionViewCell() }
            cell.shopProductListing = self.productBody?[indexPath.row]
            return cell
            default: return UICollectionViewCell()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        switch collectionView {
        case categoryCollVw :
            if let catId = self.catBody?[indexPath.row].id {
                self.selectedIndex = indexPath.row
                self.showProductList(categoryId: catId)
            }
        case productsCollVw :
            if let productId = self.productBody?[indexPath.row].id {
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = stry.instantiateViewController(withIdentifier: "ProductDetailsVC") as? ProductDetailsVC else { return }
                vc.productId = productId
                self.navigationController?.pushViewController(vc, animated: true)
            }
        default: print(indexPath.row)
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch collectionView {
        case categoryCollVw :
            return CGSize(width: (collectionView.frame.size.width / 5.5) - 6, height: (100))
        case productsCollVw :
            return CGSize(width: (collectionView.frame.size.width / 2.5) - 6, height: (224))
        default: return CGSize(width: 0, height: 0)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
}




extension VendorShopDetailsVC {
    private func translateText(text: String, label: UILabel){
        TranslationService.shared.translateText(textToTranslate: text, completion: { txt, error in
            DispatchQueue.main.async {
                if error == nil {
                    label.text = txt
                } else {
                    label.text = text
                }}
        })
    }
    
    
    // MARK: Register Xibs
    private func registerXibs(){
        self.categoryCollVw.register(UINib(nibName: "AllCategoryCVC", bundle: nil), forCellWithReuseIdentifier: "AllCategoryCVC")
        self.productsCollVw.register(UINib(nibName: "MarketPlaceOfferCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceOfferCVC")
    }
    
    // MARK: Setup Shop Data
    private func setupShowData() {
        if let vendorId = self.vendorId {
            viewModel?.getShopDelail(vendorId: vendorId, onsuccess: { resp in
                
                self.shopDetailBody = resp
                self.shopImageVw.LoadImage(baseUrl: "", imageUrl: resp?.shopDetail?.bannerImage ?? "")
                self.UserImageVw.LoadImage(baseUrl: "", imageUrl: resp?.shopDetail?.logo ?? "")
                self.translateText(text: "\(resp?.shopDetail?.shopAddress?.capitalized ?? "") \n\(resp?.shopDetail?.city?.capitalized ?? "") \n\(resp?.shopDetail?.state?.capitalized ?? "") \n\(resp?.shopDetail?.country?.capitalized ?? "")", label: self.shopAddresslbl)
                self.shopContactlbl.text = "\(resp?.shopDetail?.email ?? "")\n\(resp?.shopDetail?.phone ?? "")\n\(resp?.shopDetail?.shopLink ?? "")"
            })
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    
    private func showCatList(){
        catListVM?.selectCategoryApi(categoryId: "", onsuccess: { [weak self] resp in
            self?.catBody = resp
            self?.categoryCollVw.reloadData()
            if (resp?.count ?? 0) > 0 {
                self?.selectedIndex = 0
                self?.showProductList(categoryId: resp?.first?.id ?? 0)
            }
        })
    }
    
    private func showProductList(categoryId: Int) {
        productsCollVw.backgroundView = nil
        viewModel?.getShopProductAPI(categoryId: categoryId, vendorId: self.vendorId ?? 0, onSuccess: { [weak self] resp in
            self?.productBody = resp
            if resp?.count == 0 {
                self?.productsCollVw.setNoDataMessage(NSLocalizedString("No product found",comment: ""), txtColor: .white)
            }else {
                self?.productsCollVw.backgroundView = nil
            }
            self?.categoryCollVw.reloadData()
            self?.productsCollVw.reloadData()
        })
    }
    
    private func getShopRating(onSuccess:@escaping ()->Void ){
        if let shopId = self.shopDetailBody?.shopDetail?.id {
            viewModel?.getShopRating(shopId: shopId, onsuccess: { [weak self] resp in
                self?.ratingStarLbl.text = String(format: "%.1f", (resp?.avgRating ?? 0))
                self?.ratingRecoLbl.text = "\(String(format: "%.1f", (resp?.recommendation ?? 0)))%"
                self?.ratingCountLbl.text = "Ratings & Reviews (\(resp?.totalCount?.description ?? ""))"
                self?.fiveStarVw.setProgress(Float(resp?.rat5 ?? 0) / 100, animated: true)
                self?.fourStarVw.setProgress( Float(resp?.rat4 ?? 0) / 100, animated: true)
                self?.threeStarVw.setProgress(Float(resp?.rat3 ?? 0) / 100, animated: true)
                self?.twoStarVw.setProgress(Float(resp?.rat2 ?? 0) / 100 , animated: true)
                self?.oneStarVw.setProgress(Float(resp?.rat1 ?? 0) / 100, animated: true)
                self?.totalReviewCount.text = "\(resp?.totalCount?.description ?? "0") Reviews"
                onSuccess()
            })
        }
        
    }
    
    
    // MARK: Change color and hide view
    private func setButtonUI(btn1: UIButton,btn2: UIButton,btn3: UIButton,view1: UIView,view2: UIView,view3: UIView){
        btn1.backgroundColor = AppColors.newOrangeColor.value
        btn2.backgroundColor = .clear
        btn3.backgroundColor = .clear
        btn1.setTitleColor(.white, for: .normal)
        btn2.setTitleColor(.lightGray, for: .normal)
        btn3.setTitleColor(.lightGray, for: .normal)
        view1.isHidden = false
        view2.isHidden = true
        view3.isHidden = true
    }
}

