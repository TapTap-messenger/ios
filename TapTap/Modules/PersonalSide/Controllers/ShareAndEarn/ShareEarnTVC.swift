//
//  Share&EarnTVC.swift
//  TapTap
//
//  Created by cqlm2 on 22/05/24.
//

import UIKit
import Cosmos
class ShareEarnTVC: UITableViewCell {
    @IBOutlet weak var productImgVw : UIImageView!
    @IBOutlet weak var productNamelbl :  UILabel!
    @IBOutlet weak var averageRatingLbl :  UILabel!
    @IBOutlet weak var ratingVw : CosmosView!
    @IBOutlet weak var totalRatingLbl :  UILabel!
    @IBOutlet weak var offerLbl : UILabel!
    @IBOutlet weak var shippingLbl : UILabel!
    @IBOutlet weak var availableLbl :  UILabel!
    @IBOutlet weak var priceLbl : UILabel!
    @IBOutlet weak var productConditionLbl : UILabel!
    @IBOutlet weak var shareBtn : UIButton!
    @IBOutlet weak var provisionRateLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    var listing: ShareEarnBody? {
        didSet {
            priceLbl.text = "$ \(listing?.mrp ?? "")"
            if listing?.productImages?.count == 0 {
                productImgVw.LoadImage(baseUrl: productImgURL, imageUrl: listing?.image ?? "")
            }else {
                productImgVw.LoadImage(baseUrl: "", imageUrl: listing?.image ?? "")
            }
            offerLbl.text = ""
            provisionRateLbl.text = "\(listing?.provisionRate?.description ?? "0")%"
            averageRatingLbl.text = listing?.avgRating ?? ""
            ratingVw.rating = Double(listing?.avgRating ?? "") ?? 0
//            if listing?.specialOffer == "" && listing?.volumeDiscount == ""{
//
//            } else if listing?.specialOffer != "" && listing?.volumeDiscount == "" {
//                self.tranlateText(text: "\(listing?.specialOffer ?? "")% Special offer", label: offerLbl)
//            } else if  listing?.specialOffer == "" && listing?.volumeDiscount != "" {
//                self.tranlateText(text: "\(listing?.volumeDiscount ?? "") volume dis.", label: offerLbl)
//            } else {
//                self.tranlateText(text: "\(listing?.specialOffer ?? "")% Special offer (\(listing?.volumeDiscount ?? "") volume dis.)", label: offerLbl)
//            }
            self.tranlateText(text: listing?.productcondition ?? "", label: productConditionLbl)
            self.tranlateText(text: "Available \(listing?.quantity?.description ?? "0")", label: availableLbl)
            self.tranlateText(text: listing?.name ?? "", label: productNamelbl)
            self.tranlateText(text: "\(listing?.shippingtype?.capitalized.uppercased() ?? "") SHIPPING", label: shippingLbl)
            totalRatingLbl.text = listing?.ratingCount?.description ?? "0"
        }
    }
    
}
extension ShareEarnTVC {
    func tranlateText(text: String, label: UILabel){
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
