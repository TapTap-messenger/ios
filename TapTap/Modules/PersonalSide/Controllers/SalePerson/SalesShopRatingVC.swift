//
//  SalesShopRatingVC.swift
//  TapTap
//
//  Created by cql199 on 24/08/22.
//

import UIKit
import Cosmos

struct ratingData {
    var rat5 : Int?
    var rat4: Int?
    var rat3: Int?
    var rat2: Int?
    var rat1: Int?
    var avgRating: Int?
    var shopRated: Int?
}

class SalesShopRatingVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblAvrageRating: UILabel!
    @IBOutlet weak var viewStar: CosmosView!
    @IBOutlet weak var fiveStarVw: UIProgressView!
    @IBOutlet weak var fourStarVw: UIProgressView!
    @IBOutlet weak var threeStarVw: UIProgressView!
    @IBOutlet weak var twoStarVw: UIProgressView!
    @IBOutlet weak var oneStarVw: UIProgressView!
    @IBOutlet weak var lblTotalRating: UILabel!
    //MARK: - VARIABLES
    private var viewModel = GetallShopDetailsAndProductViewModel()
    private var listData =  ShopDetailModelBody()
    private var shopId = Int()
    var shopRated = Int()
    var ratingBody = ratingData()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.viewStar.isUserInteractionEnabled = false
        apiCall()
    }

    
    //MARK: - ACTION
    @IBAction func btnRateNowAction(_ sender: UIButton) {
        if self.shopRated == 1 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.addReviewError.rawValue, comment: ""))
        }else {
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "GiveRatingVC") as! GiveRatingVC
            vc.shopIdInt = self.shopId
            vc.modalPresentationStyle = .overFullScreen
            vc.callBack = {
                self.apiCall()
            }
            self.navigationController?.present(vc, animated: true)
        }
        
    }
}

//MARK: - API'S
extension SalesShopRatingVC {
    private func apiCall(){
        
        viewModel.getShopDelail(vendorId: publicVernderID) { data in
            self.shopId  = data?.shopDetail?.id ?? 0
            self.viewModel.getShopRating(shopId: data?.shopDetail?.id ?? 0) { resp in
                let rat5 =  resp?.rat5 ?? 0
                let rat4 = resp?.rat4 ?? 0
                let rat3 = resp?.rat3 ?? 0
                let rat2 = resp?.rat2 ?? 0
                let rat1 = resp?.rat1 ?? 0
                let avgRating = resp?.avgRating ?? 0
                self.shopRated = resp?.shopRated ?? 0
                
                self.fiveStarVw.setProgress(Float(rat5) / 100, animated: true)
                self.fourStarVw.setProgress(Float(rat4) / 100 , animated: true)
                self.threeStarVw.setProgress(Float(rat3) / 100, animated: true)
                self.twoStarVw.setProgress(Float(rat2) / 100, animated: true)
                self.oneStarVw.setProgress(Float(rat1) / 100, animated: true)
                self.lblAvrageRating.text = "\(avgRating)"
                self.viewStar.rating = Double(avgRating)
                self.lblTotalRating.text = "Based on \(String(format: "%.1f", self.shopRated)) reviews"
            }
        }
    }
}

