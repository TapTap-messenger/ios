//
//  MarketPlaceOfferCVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit

class MarketPlaceOfferCVC: UICollectionViewCell {
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var ratingLbl: UILabel!
    @IBOutlet weak var priceLbl: UILabel!
    @IBOutlet weak var desLbl:  UILabel!
    @IBOutlet weak var btnLike: UIButton!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var viewSharePercentage: UIView!
    
    func setDummyData() {
        btnLike.isHidden = true
        btnShare.isHidden = false
        viewSharePercentage.isHidden = false
        titleLbl.textColor = AppColors.appColor.value
        ratingLbl.textColor = AppColors.appColor.value
        priceLbl.textColor = AppColors.appColor.value
        desLbl.textColor = AppColors.appColor.value
    }
    
    
    var shopProductListing : ProductDetaiBody? {
        didSet {
            btnLike.isHidden = true
            btnShare.isHidden = true
            viewSharePercentage.isHidden = true
            imgVw.LoadImage(baseUrl: "", imageUrl: shopProductListing?.productImages?.first?.image ?? "")
            ratingLbl.text = shopProductListing?.avgRating ?? "0.0"
            priceLbl.text = "$ \(shopProductListing?.mrp ?? "0.0")"
            self.translateText(text: shopProductListing?.name ?? "", label: titleLbl)
            self.translateText(text: shopProductListing?.description ?? "", label: desLbl)
        }
    }
    
    var LatestOfferListing : LatestOffer? {
        didSet {
            btnShare.isHidden = true
            viewSharePercentage.isHidden = true
            btnLike.isHidden = false
            imgVw.LoadImage(baseUrl: "", imageUrl: LatestOfferListing?.image ?? "")
            ratingLbl.text = LatestOfferListing?.avgRating ?? "0.0"
            priceLbl.text = "$ \(LatestOfferListing?.mrp ?? "0.0")"
            btnLike.isSelected = LatestOfferListing?.isFav == 1 ? true : false
            self.translateText(text: LatestOfferListing?.description ?? "", label: desLbl)
            self.translateText(text: LatestOfferListing?.name ?? "", label: titleLbl)
        }
    }

}
extension MarketPlaceOfferCVC {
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
}
