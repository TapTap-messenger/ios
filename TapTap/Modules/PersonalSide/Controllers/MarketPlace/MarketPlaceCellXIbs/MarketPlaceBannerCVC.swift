//
//  MarketPlaceBannerCVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit

class MarketPlaceBannerCVC: UICollectionViewCell {
    @IBOutlet weak var bannerImgVw: UIImageView!
    
    var bannerListing : Banner?{
        didSet{
            self.bannerImgVw.LoadImage(baseUrl: "", imageUrl: bannerListing?.image ?? "")
        }
    }
    

}
