//
//  AllCategoryCVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit

class AllCategoryCVC: UICollectionViewCell {

    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var bgView: UIView!
    var shopCatListing : SelectedCategory? {
        didSet {
            
            TranslationService.shared.translateText( textToTranslate: shopCatListing?.name ?? "", completion: { txt, error in
                 if error == nil {
                     DispatchQueue.main.async {
                         self.titleLbl.text = txt
                     }
                 } else {
                     DispatchQueue.main.async {
                         self.titleLbl.text = self.shopCatListing?.name ?? ""
                     }
                 }
            })
            imgVw.LoadImage(baseUrl: "", imageUrl: shopCatListing?.image ?? "")
        }
    }
    
    
    var listing : CategoryBody? {
        didSet {
            imgVw.LoadImage(baseUrl: "", imageUrl: listing?.image ?? "")
            TranslationService.shared.translateText(textToTranslate: listing?.name ?? "", completion: { txt, error in
                DispatchQueue.main.async {
                    if error == nil {
                        self.titleLbl.text = txt
                    }else {
                        self.titleLbl.text = self.listing?.name ?? ""
                    }
                }
            })
        }
    }

}
