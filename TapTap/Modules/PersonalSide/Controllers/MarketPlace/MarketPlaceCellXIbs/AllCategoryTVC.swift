//
//  AllCategoryTVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit
import Cosmos
class AllCategoryTVC: UITableViewCell {

    @IBOutlet weak var productImgVw : UIImageView!
    @IBOutlet weak var productNamelbl :  UILabel!
    @IBOutlet weak var averageRatingLbl :  UILabel!
    @IBOutlet weak var ratingVw : CosmosView!
    @IBOutlet weak var totalRatingLbl :  UILabel!
    @IBOutlet weak var offerLbl : UILabel!
    @IBOutlet weak var shippingLbl : UILabel!
    @IBOutlet weak var availableLbl :  UILabel!
    @IBOutlet weak var priceLbl : UILabel!
    @IBOutlet weak var favBtn : UIButton!
    @IBOutlet weak var productConditionLbl: UILabel!
    
    var listing : SubCatBody?{
        didSet {
            priceLbl.text = "$ \(listing?.mrp ?? "")"
            if let img = listing?.productImages?.first {
                productImgVw.LoadImage(baseUrl: "", imageUrl: img.image ?? "")
            }
            productConditionLbl.text = listing?.productcondition?.capitalized.uppercased() ?? "N/A"
            favBtn.isSelected = listing?.isFav == 1 ? true : false
            averageRatingLbl.text = listing?.avgRating ?? "0.0"
            ratingVw.rating = Double(listing?.avgRating ?? "0") ?? 0.0
            totalRatingLbl.text = "(\(listing?.ratingCount?.description ?? "0"))"
            if listing?.specialOffer == "" && listing?.VolumeDiscount == "" {
                offerLbl.text = ""
            } else if listing?.specialOffer != "" && listing?.VolumeDiscount == "" {
                self.tranlateText(text: "$ \(listing?.specialOffer ?? "")% Special offer", label: offerLbl)
            } else if  listing?.specialOffer == "" && listing?.VolumeDiscount != "" {
                self.tranlateText(text: "$ \(listing?.VolumeDiscount ?? "") volume dis.", label: offerLbl)
            } else {
                self.tranlateText(text: "$ \(listing?.specialOffer ?? "")% Special offer (\(listing?.VolumeDiscount ?? "") volume dis.)", label: offerLbl)
            }
            let deliverytype = listing?.deliverytype == "1" ? "Pickup" : "Delivery"
            self.tranlateText(text: "\(deliverytype)", label: shippingLbl)
            self.tranlateText(text: listing?.name ?? "", label: productNamelbl)
            self.tranlateText(text: "Available \(listing?.quantity?.description ?? "0")", label: availableLbl)
        }
    }
    
}
extension AllCategoryTVC {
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

