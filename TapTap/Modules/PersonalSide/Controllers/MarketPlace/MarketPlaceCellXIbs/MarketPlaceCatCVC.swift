//
//  MarketPlaceCatCVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit

class MarketPlaceCatCVC: UICollectionViewCell {
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var bgVw: UIView!
    var categoryListing : SelectedCategory? {
        didSet {
            imgVw.LoadImage(baseUrl: "", imageUrl: categoryListing?.image ?? "")
            TranslationService.shared.translateText(textToTranslate: categoryListing?.name ?? "", completion: { txt, error in
                DispatchQueue.main.async {
                    if error == nil {
                        self.titleLbl.text = txt
                    } else {
                        self.titleLbl.text = self.categoryListing?.name ?? ""
                    }
                }
            })
        }
    }
}
