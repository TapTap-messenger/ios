//
//  TabHomeCVC.swift
//  TapTap
//
//  Created by cql136 on 04/08/22.
//

import UIKit
import Kingfisher

class TabHomeCVC: UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var imgType: UIImageView!
    @IBOutlet weak var postImage: UIImageView!
    
    
    var postsListing : HomeListModelBody? {
        didSet {
            
            if let groupId = postsListing?.groupId, groupId != 0 {
                imgType.image = UIImage(named: "share-02")?.withRenderingMode(.alwaysTemplate)
                self.imgType.tintColor = AppColors.yellowNew.value
            } else if let mediaType = postsListing?.mediatype {
                if mediaType == 1 {
                    imgType.image = UIImage(named: "ic_photo_insta")?.withRenderingMode(.alwaysTemplate)
                } else {
                    imgType.image = UIImage(named: "ic_reel")?.withRenderingMode(.alwaysTemplate)
                }
                self.imgType.tintColor = AppColors.yellowNew.value
            }
            
            if let mediaType = postsListing?.mediatype {
                if mediaType == 1 {
                    postImage.imageLoad2(imageUrl: postsListing?.media ?? "")
                } else {
                    postImage.imageLoad2(imageUrl: postsListing?.mediathumbnail ?? "")
                }
            }
        }
    }
    
    
    
    var storyListing: StoryModelLocal? {
        didSet {
           
            if let mediaType = storyListing?.type {
                if mediaType == 1 {
                    postImage.imageLoad2(imageUrl: storyListing?.media ?? "")
                    imgType.image = UIImage(named: "ic_photo_insta")?.withRenderingMode(.alwaysTemplate)
                    self.imgType.tintColor = AppColors.yellowNew.value
                } else {
                    let url = URL(string:(storyListing?.media ?? ""))!
                    postImage.kf.setImage(with: AVAssetImageDataProvider(assetURL: url, seconds: 1))
                    imgType.image = UIImage(named: "ic_reel")?.withRenderingMode(.alwaysTemplate)
                    self.imgType.tintColor = AppColors.yellowNew.value
                }
            }
        }
    }
    
    
}

