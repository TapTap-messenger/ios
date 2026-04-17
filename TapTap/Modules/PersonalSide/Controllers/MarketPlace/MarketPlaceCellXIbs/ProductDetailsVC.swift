//
//  ProductDetailsVC.swift
//  TapTap
//
//  Created by cqlm2 on 29/03/24.
//

import UIKit
import Cosmos
import DropDown

class ProductDetailsVC: UIViewController {
    
    @IBOutlet weak var scrollVw: UIScrollView!
    @IBOutlet weak var sellerNameLbl: UILabel!
    @IBOutlet weak var sellerImgVw: UIImageView!
    @IBOutlet weak var productNameLbl : UILabel!
    @IBOutlet weak var avgRatingLbl : UILabel!
    @IBOutlet weak var totalRatingLbl : UILabel!
    @IBOutlet weak var ratingVw : CosmosView!
    @IBOutlet weak var priceLbl : UILabel!
    @IBOutlet weak var productImgVw : UIImageView!
    @IBOutlet weak var shippingTypelbl : UILabel!
    @IBOutlet weak var stateLbl : UILabel!
    @IBOutlet weak var colorTF : UITextField!
    @IBOutlet weak var sizeTF : UITextField!
    @IBOutlet weak var amountTF : UITextField!
    @IBOutlet weak var publishedLbl : UILabel!
    @IBOutlet weak var collVw : UICollectionView!
    @IBOutlet weak var descriptionVw: UIView!
    @IBOutlet weak var shopGuidelinesVw: UIView!
    @IBOutlet weak var ratingReviewVw: UIView!
    @IBOutlet weak var reviewTblVw: UITableView!
    @IBOutlet weak var tblHeight: NSLayoutConstraint!
    @IBOutlet weak var descriptionLbl: UILabel!
    @IBOutlet weak var descBtnOutlet: UIButton!
    @IBOutlet weak var shopGuidelinesBtnOutlet: UIButton!
    @IBOutlet weak var ratingReviewBtnOutlet: UIButton!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblDeliveryType: UILabel!
    @IBOutlet weak var sizeVw: UIView!
    @IBOutlet weak var amountVw: UIView!
    @IBOutlet weak var colorVw: UIView!
    @IBOutlet weak var fiveStarVw: UIProgressView!
    @IBOutlet weak var fourStarVw: UIProgressView!
    @IBOutlet weak var threeStarVw: UIProgressView!
    @IBOutlet weak var twoStarVw: UIProgressView!
    @IBOutlet weak var oneStarVw: UIProgressView!
    @IBOutlet weak var btnShareOutlet: UIButton!
    @IBOutlet weak var btnAddToCartOutlet: UIButton!
    @IBOutlet weak var discountLbl: UILabel!
    var productId : Int?
    lazy var viewModel = ProductDetailsOrListViewModel()
    lazy var cartViewModel = CartItemsViewModel()
    lazy var ratingViewModel = GetallShopDetailsAndProductViewModel()
    weak var addReviewVM : OrderListingViewModel? {
        return OrderListingViewModel()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        reviewTblVw.delegate = self
        reviewTblVw.dataSource = self
        colorTF.delegate = self
        sizeTF.isUserInteractionEnabled = false
        amountTF.isUserInteractionEnabled = false
        btnAddToCartOutlet.isHidden = Store.userDetails?.role == 1 ? false : true
        reviewTblVw.register(UINib(nibName: "ReviewsTVC", bundle: nil), forCellReuseIdentifier: "ReviewsTVC")
        self.collVw.register(UINib(nibName: "ProductImageCVC", bundle: nil), forCellWithReuseIdentifier: "ProductImageCVC")
        initializeDetailsAPI()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(true)
        reviewTblVw.removeObserver(self, forKeyPath: "contentSize")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        reviewTblVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    
    // MARK: - Initialize Detail API
    private func initializeDetailsAPI() {
        if let productId = self.productId {
            viewModel.productDetailAPI(productID: productId) {
                if let data = self.viewModel.productBody {
                    self.productImgVw.LoadImage(baseUrl: "", imageUrl: data.productImages?.first?.image ?? "")
                    self.sellerImgVw.LoadImage(baseUrl: userImageURL, imageUrl: data.providerImage ?? "")
                    self.traslateText(text: data.name?.capitalized ?? "", lbl: self.productNameLbl)
                    self.traslateText(text: data.description?.capitalized ?? "", lbl: self.descriptionLbl)
                    self.traslateText(text: data.productcondition ?? "", lbl: self.stateLbl)
                    self.traslateText(text: "Address: \(data.country ?? "")", lbl: self.lblAddress)
                    let deliverytype = data.deliverytype == "1" ? "Pickup" : "Delivery"
                    self.traslateText(text: "\(deliverytype)", lbl: self.shippingTypelbl)
                    self.traslateText(text: "Delivery Type: \(data.deliverytype == "1" ? "Pickup" : "Delivery")", lbl: self.lblDeliveryType)
                    self.avgRatingLbl.text = data.avgRating ?? "0.0"
                    self.discountLbl.text = "\(data.provisionRate?.description ?? "0")%"
                    self.ratingVw.rating = Double(data.avgRating ?? "0") ?? 0
                    self.totalRatingLbl.text = "(\(data.ratingCount?.description ?? "0"))"
                    self.sellerNameLbl.text = data.providerName?.capitalized ?? ""
                    self.priceLbl.text = "$ \(data.mrp ?? "")"
                    self.colorVw.isHidden = data.productOptions?.count == 0 ? true : false
                    self.collVw.reloadData()
                }
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    
    // MARK: Setup Ratings of the product
    private func setUpRatingReview(){
        if let shopID = self.viewModel.productBody?.shopId {
            ratingViewModel.getShopRating(shopId: shopID) { resp in
                let rat5 =  resp?.rat5 ?? 0
                let rat4 = resp?.rat4 ?? 0
                let rat3 = resp?.rat3 ?? 0
                let rat2 = resp?.rat2 ?? 0
                let rat1 = resp?.rat1 ?? 0
                self.fiveStarVw.setProgress(Float(rat5) / 100, animated: true)
                self.fourStarVw.setProgress(Float(rat4) / 100 , animated: true)
                self.threeStarVw.setProgress(Float(rat3) / 100, animated: true)
                self.twoStarVw.setProgress(Float(rat2) / 100, animated: true)
                self.oneStarVw.setProgress(Float(rat1) / 100, animated: true)
                self.showSeletedButton(btn1: self.ratingReviewBtnOutlet, btn2: self.shopGuidelinesBtnOutlet, btn3: self.descBtnOutlet)
                self.descriptionVw.isHidden = true
                self.shopGuidelinesVw.isHidden = true
                self.ratingReviewVw.isHidden = false
            }
        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            if (keyPath == "contentSize") {
                if let newvalue = change?[.newKey] {
                    let newsize  = newvalue as! CGSize
                    tblHeight.constant = newsize.height
                }
            }
        }
    
    
    func showSeletedButton(btn1: UIButton,btn2: UIButton,btn3: UIButton) {
        btn1.isSelected = true
        btn2.isSelected = false
        btn3.isSelected = false
    }
    
    
    @IBAction func btnBack (_ sender : UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnContactSeller (_ sender : UIButton) {
        if let data = self.viewModel.productBody , let vendorID = data.vendorID {
            let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "VendorShopDetailsVC") as? VendorShopDetailsVC else { return }
            vc.vendorId = vendorID
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnShare (_ sender : UIButton) {
        if let productId = self.productId {
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ShareProductVC") as? ShareProductVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnCalculateTime (_ sender : UIButton) {
    }
    
    @IBAction func btnBuyNow (_ sender : UIButton) {
    }
    
    @IBAction func btnAddReview (_ sender: UIButton) {
        if let data = self.viewModel.productBody , let  productID =  data.id{
            let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = stry.instantiateViewController(withIdentifier: "RateReviewPopupVC") as! RateReviewPopupVC
            vc.modalPresentationStyle = .overCurrentContext
            vc.ratingCallBack  = { rating, review in
                self.addReviewVM?.addProductReviewAPI(productId: productID, review: review, rating: rating) {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Product rating & review added", comment: ""))
                }
            }
            self.present(vc, animated: true)
        }
    }
    
    @IBAction func btnAddToCart (_ sender : UIButton) {
        let locale = Locale.current
        if self.viewModel.productBody?.productOptions?.count == 0 {
                guard let country = locale.regionCode, let countryName = locale.localizedString(forRegionCode: country),let productId = self.productId  else { return }
                cartViewModel.addCartItemApi(productId: productId, country: countryName, qty: 1,color: "",size: "" ,price:"") {
                    if self.viewModel.productBody?.deliverytype == "1" {
                        self.tabBarController?.selectedIndex = 2
                    }else {
                        self.goToDeliveryOptions()
                    }
                    
                }
        } else {
            if colorTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                CommonUtilities.shared.showAlert(message: "Please select color")
            } else if sizeTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                CommonUtilities.shared.showAlert(message: "Please select size")
            } else {
                guard let country = locale.regionCode, let countryName = locale.localizedString(forRegionCode: country),let productId = self.productId  else { return }
                cartViewModel.addCartItemApi(productId: productId, country: countryName, qty: 1,color: self.colorTF.text ?? "",size: sizeTF.text ?? "" ,price: amountTF.text ?? "") {
                    if self.viewModel.productBody?.deliverytype == "1" {
                        self.tabBarController?.selectedIndex = 2
                    }else {
                        self.goToDeliveryOptions()
                    }
                }
            }
        }
    }
    
    @IBAction func btnShareAndEarn (_ sender : UIButton) {
        if let productId = self.productId {
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ShareProductVC") as? ShareProductVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    @IBAction func btnDesciption (_ sender : UIButton) {
        showSeletedButton(btn1: descBtnOutlet, btn2: shopGuidelinesBtnOutlet, btn3: ratingReviewBtnOutlet)
        descriptionVw.isHidden = false
        shopGuidelinesVw.isHidden = true
        ratingReviewVw.isHidden = true
    }
    
    @IBAction func btnShopGuidelines (_ sender : UIButton) {
        showSeletedButton(btn1: shopGuidelinesBtnOutlet, btn2: descBtnOutlet, btn3: ratingReviewBtnOutlet)
        descriptionVw.isHidden = true
        shopGuidelinesVw.isHidden = false
        ratingReviewVw.isHidden = true
    }
    
    @IBAction func btnRatingReview (_ sender : UIButton) {
        setUpRatingReview()
    }
    
}

extension ProductDetailsVC : UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        
        if textField == colorTF {
            let dropDown = DropDown()
            dropDown.dataSource = viewModel.productBody?.productOptions?.map({$0.color ?? ""}) ?? []
            dropDown.anchorView = colorTF
            dropDown.width = colorTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (colorTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                self?.colorTF.text = item
                self?.sizeVw.isHidden = false
                self?.amountVw.isHidden = false
                self?.amountTF.text =  self?.viewModel.productBody?.productOptions?[index].amount ?? ""
                self?.sizeTF.text =  self?.viewModel.productBody?.productOptions?[index].size ?? ""
//                self?.viewModel.productSizeAPI(color: item, productId: self?.productId ?? 0, onSuccess: {
//                    if self?.viewModel.amountAccColorBody?.count == 0 {
//                        CommonUtilities.shared.showAlert(message: "No size found for selected color")
//                    } else {
//                        self?.sizeVw.isHidden = false
//                    }
//                })
            }
            return false
        }
//        else if textField == sizeTF {
//            let dropDown = DropDown()
//            dropDown.dataSource = self.viewModel.amountAccColorBody?.map({$0.size ?? ""}) ?? []
//            dropDown.anchorView = sizeTF
//            dropDown.width = sizeTF.frame.width
//            dropDown.bottomOffset = CGPoint(x: 0, y: (sizeTF as AnyObject).frame.size.height)
//            dropDown.show()
//            dropDown.direction = .bottom
//            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
//                self?.amountVw.isHidden = false
//                self?.amountTF.text = self?.viewModel.amountAccColorBody?[index].amount ?? ""
//            }
//            return false
//        }
        
        return true
    }
}


extension ProductDetailsVC : UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.productBody?.productImages?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "ProductImageCVC", for: indexPath ) as? ProductImageCVC else {
            return UICollectionViewCell()
        }
        cell.imgVw.LoadImage(baseUrl: "", imageUrl: viewModel.productBody?.productImages?[indexPath.row].image ?? "")
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.productImgVw.LoadImage(baseUrl: "", imageUrl: viewModel.productBody?.productImages?[indexPath.row].image ?? "")
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (60) - 8, height: 60)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
}

extension ProductDetailsVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = reviewTblVw.dequeueReusableCell(withIdentifier: "ReviewsTVC") as? ReviewsTVC else {
            return UITableViewCell()
        }
        return cell
    }
}
extension ProductDetailsVC {
    
    func goToDeliveryOptions(){
       let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc  = stry.instantiateViewController(withIdentifier: "DeliveryOptionVC") as? DeliveryOptionVC else { return }
        vc.vendorID = self.viewModel.productBody?.vendorID ?? 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func traslateText(text:String,lbl:UILabel) {
        TranslationService.shared.translateText(textToTranslate: text, completion: { txt, error in
            DispatchQueue.main.async {
                if error == nil {
                    lbl.text = txt?.capitalized
                } else {
                    lbl.text = text
                }
            }
        })
    }
    
}
