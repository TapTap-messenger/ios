//
//  ProfileInfoCVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit
import SkeletonView
class ProfileInfoCVC: UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var deletBtn: UIButton!
    @IBOutlet weak var imgThumbnailType: UIImageView!
    
    var listing : Row? {
        didSet {
            deletBtn.isHidden =  listing?.userID == Store.userDetails?.id ? false : true
            profileImage.imageLoad2(imageUrl: listing?.mediathumbnail ?? "")
            if let mediaType = listing?.mediatype {
              imgThumbnailType.image = mediaType == 1 ? UIImage(named: "ic_photo_insta") : UIImage(named: "ic_reel")
            }
        }
    }
    
    
}
