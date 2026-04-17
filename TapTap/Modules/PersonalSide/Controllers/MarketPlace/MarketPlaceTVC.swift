//
//  MarketPlaceTVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit

class MarketPlaceTVC: UITableViewCell {
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var collHeight : NSLayoutConstraint!
    @IBOutlet weak var topVw: UIView!
    @IBOutlet weak var btnSeeAll : UIButton!
    @IBOutlet weak var seeAllVw: UIView!
    @IBOutlet weak var titleLbl: UILabel!
    
    var body : MarketPlaceBody?
    var catCallBack : ((Int)->())?
    var productCallBack: ((Int)->())?
    lazy var favVM = FavProductViewModel()
    var timer: Timer?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collVw.delegate = self
        collVw.dataSource = self
        self.collVw.register(UINib(nibName: "MarketPlaceCatCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceCatCVC")
        self.collVw.register(UINib(nibName: "MarketPlaceBannerCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceBannerCVC")
        self.collVw.register(UINib(nibName: "MarketPlaceOfferCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceOfferCVC")
    }
    
    func initializeCellData(dataBody:MarketPlaceBody?){
        self.body = dataBody
        self.startTimer()
        self.collVw.reloadData()
    }
    
    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(scrollCollectionView), userInfo: nil, repeats: true)
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc func scrollCollectionView() {
        guard let collView = collVw,collView.tag == 1 else {
            return
        }
        
        let contentOffset = collView.contentOffset
        let boundsWidth = collView.bounds.size.width
        
        var nextPage = Int(contentOffset.x / boundsWidth) + 1
        if nextPage >= collView.numberOfItems(inSection: 0) {
            nextPage = 0
        }
        let newOffset = CGPoint(x: CGFloat(nextPage) * boundsWidth, y: contentOffset.y)
        collView.setContentOffset(newOffset, animated: true)
    }
    

    @objc func btnAddToFav(_ sender : UIButton){
        print("btnAddToFav")
        if let productId = self.body?.latestOffers?[sender.tag].id,let isFav = self.body?.latestOffers?[sender.tag].isFav {
            favVM.addToFavApi(productId: productId) {
                let point = sender.convert(CGPoint.zero, to: self.collVw)
                if let indexPath = self.collVw.indexPathForItem(at: point) {
                    let cell = self.collVw.cellForItem(at: indexPath) as! MarketPlaceOfferCVC
                    self.body?.latestOffers?[sender.tag].isFav = isFav == 1 ? 0 : 1
                    cell.btnLike.isSelected =  self.body?.latestOffers?[sender.tag].isFav == 1 ? true : false
                }
            }
        }
    }
    
}
extension MarketPlaceTVC : UICollectionViewDelegate , UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 0 {
            return self.body?.selectedCategories?.count ?? 0
            //min(3, self.body?.selectedCategories?.count ?? 0)
        }else if collectionView.tag == 1 {
            return self.body?.banner?.count ?? 0
        }else {
            return self.body?.latestOffers?.count ?? 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView.tag == 0 {
            guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "MarketPlaceCatCVC", for: indexPath ) as? MarketPlaceCatCVC else {
                return UICollectionViewCell()
            }
            cell.categoryListing =  self.body?.selectedCategories?[indexPath.row]
            return cell
        } else if collectionView.tag == 1 {
            guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "MarketPlaceBannerCVC", for: indexPath ) as? MarketPlaceBannerCVC else {
                return UICollectionViewCell()
            }
            cell.bannerListing = self.body?.banner?[indexPath.row]
            return cell
        } else {
            guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "MarketPlaceOfferCVC", for: indexPath ) as? MarketPlaceOfferCVC else {
                return UICollectionViewCell()
            }
            cell.btnLike.tag = indexPath.row
            cell.btnLike.addTarget(self, action: #selector(btnAddToFav(_:)), for: .touchUpInside)
            cell.LatestOfferListing  = self.body?.latestOffers?[indexPath.row]
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView.tag == 0 {
            return CGSize(width: (collectionView.frame.size.width / 2.5) - 10 , height: 170)
        }else if collectionView.tag == 1 {
            return CGSize(width: ((collectionView.frame.size.width ) / 1) , height: 150)
        }else {
            return CGSize(width: (collectionView.frame.size.width / 2.3) - 10 , height: 214)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView.tag == 0 || collectionView.tag == 2{
            self.catCallBack?(indexPath.row )
        }
    }
    
    
}
