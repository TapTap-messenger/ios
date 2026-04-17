//
//  SalesPersonVC.swift
//  TapTap
//
//  Created by cql136 on 24/08/22.
//

import UIKit
import SkeletonView
var publicVernderID = Int()

class SalesPersonVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var imgCover: UIImageView!
    @IBOutlet weak var SalePersonOptionsCV: UICollectionView!
    @IBOutlet weak var collectionViewList: UICollectionView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var btnFav: UIButton!
    @IBOutlet weak var btnSideMenu: UIButton!
    @IBOutlet weak var imageFav: UIImageView!
    
    //MARK: - VARIABLES
    private var arraryText = ["Shop home page","Shop top products","Shop rating","Shop contact","Shop details"]
    private var indexx = Int()
    private var viewModel = GetallShopDetailsAndProductViewModel()
    private var listData =  ShopDetailModelBody()
    private var userId = Int()
     var useraName = String()
     var userImage = String()
    private var addFavViewModel = FavProductViewModel()
    private var isAnim = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()}
    
    //MARK: - FUNCTION
    private func setup(){
        SalePersonOptionsCV.delegate = self
        SalePersonOptionsCV.dataSource = self
        addSubView(storyBoard: "PersonalUse", controllerName: "SalesProductListingVC")
        getApiCall()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnFavAction(_ sender: UIButton) {
        addToFavShop()
    }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnChat(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard
            .instantiateViewController(withIdentifier: "WebRTCChatVC") as! WebRTCChatVC
        vc.otherUserID = String(userId)
        vc.userName = useraName
        vc.userImage = userImage
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: - COLLECTIONVIEW DELEGATE DATASOURCE FLOWLAYOUT
extension SalesPersonVC : UICollectionViewDelegate , UICollectionViewDataSource ,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isAnim {
            return 1
        }
        else {
            return arraryText.count
        }
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell  = SalePersonOptionsCV.dequeueReusableCell(withReuseIdentifier: "SalePersonOptionsCVC", for: indexPath) as! SalePersonOptionsCVC
       
        
        //animation
        if isAnim {
            rootView.isUserInteractionEnabled = false
            imgCover.showAnimatedGradientSkeleton()
//            cell.backView.showAnimatedGradientSkeleton()
        }
        else {
            rootView.isUserInteractionEnabled = true
            imgCover.hideSkeleton()
//            cell.backView.hideSkeleton()
        }

        //--------
        if indexPath.row == indexx {
            cell.backView.backgroundColor = .lightGray
            cell.lbl.textColor = .black
        }
        else {
            cell.backView.backgroundColor = .black
            cell.lbl.textColor = .white
        }

        //set data
        cell.lbl.text = arraryText[indexPath.row]
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        indexx = indexPath.row
        collectionView.reloadData()
        if indexx == 0 {
            addSubView(storyBoard: "PersonalUse", controllerName: "SalesProductListingVC")}
        else if indexx == 1 {
            addSubView(storyBoard: "PersonalUse", controllerName: "SalesPersonTopProductVC")}
        else if indexx == 2 {
            addSubView(storyBoard: "PersonalUse", controllerName: "SalesShopRatingVC")}
        else if indexx == 3 {
            addSubView(storyBoard: "PersonalUse", controllerName: "SalesShopContact")}
        else if indexx == 4 {
            addSubView(storyBoard: "PersonalUse", controllerName: "SalesShopDetailsVC")
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: CGFloat((SalePersonOptionsCV.frame.size.width) - 0), height: CGFloat(50))
    }
}

//MARK: - CONTAINER VIEW
extension SalesPersonVC{
    func addSubView(storyBoard:String,controllerName:String){
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        let storyBoard = UIStoryboard(name: storyBoard, bundle: nil)
        let showVC = storyBoard.instantiateViewController(withIdentifier: "\(controllerName)")
        showVC.view.frame = CGRect(x: 0, y: 0, width: self.containerView.frame.size.width, height: self.containerView.frame.size.height)
        containerView.addSubview(showVC.view)
        self.addChild(showVC)}
}

//MARK: - API'S
extension SalesPersonVC{
    private func getApiCall(){
        viewModel.getShopDelail(vendorId: publicVernderID) { data in
            self.isAnim = false
            self.listData = data ?? ShopDetailModelBody()
            self.userId = data?.shopDetail?.userID ?? 0
            self.imgCover.imageLoad2(imageUrl: self.listData.shopDetail?.bannerImage ?? "")
            if self.listData.shopDetail?.isFav == 1 {
                self.imageFav.image = UIImage(named: "heart (5)")
            }
            else {
                self.imageFav.image = UIImage(named: "Path 341")
            }
            self.SalePersonOptionsCV.reloadData()
        }}
    
    private func addToFavShop(){
        addFavViewModel.addToFavShop(shopId:  self.listData.shopDetail?.id ?? 0) {
            self.getApiCall()
        }
    }
    
    //MARK: - DARK MODE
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
