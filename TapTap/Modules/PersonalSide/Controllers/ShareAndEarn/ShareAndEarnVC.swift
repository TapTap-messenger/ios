//
//  ShareAndEarnVC.swift
//  TapTap
//
//  Created by cql136 on 10/08/22.
//

import UIKit

class ShareAndEarnVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var btnSideMenu: UIButton!
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var bannerColVw: UICollectionView!
    @IBOutlet weak var pgController: UIPageControl!
    @IBOutlet weak var offeringColVw: UICollectionView!
    @IBOutlet weak var productColVw: UICollectionView!
    @IBOutlet weak var productColVwHeight: NSLayoutConstraint!
    var imgArr = ["Ellipse1","Ellipse2","Ellipse3","Ellipse4","Ellipse5","Ellipse6"]
    var titleArr = ["All","Best Deals","Better Performance","Shorts","Jackets","House and Construction"]
    var timer: Timer?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
      //  productColVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
        pgController.numberOfPages = 4
        registerXibs()
        startTimer()
    }
    
    @IBAction func sideMenuAction(_ sender: UIButton) {
    }
    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(timeInterval: 3.0, target: self, selector: #selector(scrollCollectionView), userInfo: nil, repeats: true)
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc func scrollCollectionView() {
        guard let collView = bannerColVw else {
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
    
}

// MARK: Functions
extension ShareAndEarnVC {
    private func registerXibs() {
        pgController.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        self.bannerColVw.register(UINib(nibName: "MarketPlaceBannerCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceBannerCVC")
        self.productColVw.register(UINib(nibName: "MarketPlaceOfferCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceOfferCVC")
        self.offeringColVw.register(UINib(nibName: "ProductOfferingCVC", bundle: nil), forCellWithReuseIdentifier: "ProductOfferingCVC")
    }
    
//    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
//            if (keyPath == "contentSize") {
//                if let newvalue = change?[.newKey] {
//                    let newsize  = newvalue as! CGSize
//                    productColVwHeight.constant = newsize.height
//                    self.view.layoutIfNeeded()
//                }
//            }
//        }
}


extension ShareAndEarnVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView {
        case bannerColVw : return 4
        case offeringColVw : return imgArr.count
        case productColVw : return 10
        default:
            return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView {
        case bannerColVw :
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MarketPlaceBannerCVC", for: indexPath) as? MarketPlaceBannerCVC else { return UICollectionViewCell() }
            cell.bannerImgVw.layer.cornerRadius = 0
            return cell
        case offeringColVw :
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProductOfferingCVC", for: indexPath) as? ProductOfferingCVC else { return UICollectionViewCell() }
            cell.imgVw.image = UIImage(named: imgArr[indexPath.row])
            cell.titleLbl.text = titleArr[indexPath.row]
            return cell
        case productColVw :
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MarketPlaceOfferCVC", for: indexPath) as? MarketPlaceOfferCVC else { return UICollectionViewCell() }
            cell.setDummyData()
            return cell
        default:
            return UICollectionViewCell()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch collectionView {
        case bannerColVw :
            return CGSize(width: (collectionView.frame.size.width / 1) - 0, height: (collectionView.frame.size.height))
        case offeringColVw :
            return CGSize(width: (80) - 6, height: (120))
        case productColVw :
            return CGSize(width: (collectionView.frame.size.width / 2.5) - 6, height: (224))
        default:
            return CGSize(width: 0, height: 0)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let width = scrollView.frame.width - (scrollView.contentInset.left*2)
        let index = scrollView.contentOffset.x / width
        pgController.currentPage = Int(index)
    }
    
    
}
