//
//  ReceiverReelReplyTVC.swift
//  TapTap
//
//  Created by cqlm2 on 13/11/24.
//

import UIKit
import Kingfisher

class ReceiverReelReplyTVC: UITableViewCell {

    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var playImgIcon: UIImageView!
    @IBOutlet weak var seenImgIcon: UIImageView!
    @IBOutlet weak var msgLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var msgBgVw: UIView!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var msgTypeIcon: UIImageView!
    @IBOutlet weak var btnTranslate: UIButton!
    @IBOutlet weak var msgReactionLbl: UILabel!
    @IBOutlet weak var msgReactionVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    
    var imageURL: String?
    
    var listingData: GetMessageModelElement? {
        didSet {
            userImgVw.imageLoad2(imageUrl: imageURL ?? "")
            reactionVw.isHidden = true
            msgBgVw.isHidden = listingData?.message?.isEmpty == true
            btnTranslate.isHidden = listingData?.message?.isEmpty == true
            msgLbl.text = listingData?.message ?? ""
            let isoDate = Double(self.listingData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            dateLbl.text = date.timeAgo()
            seenImgIcon.image = listingData?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
            msgReactionVw.isHidden = (listingData?.reactions?.count == 0 || listingData?.reactions == nil) ? true : false
            msgReactionLbl.text = listingData?.reactions?.map({$0.reaction ?? ""}).joined()
            if listingData?.msgType == 8 {
                msgTypeIcon.image = UIImage(named: "reelIcon")
                imgVw.LoadImage(baseUrl: reelMediaUrl, imageUrl: (listingData?.mediaType == "1" ? listingData?.media ?? "" : listingData?.mediaThumbnail ?? ""),placeHolder: "no-image")
                playImgIcon.isHidden = listingData?.mediaType == "2" ? false : true
            } else {
                msgTypeIcon.image = UIImage(named: "storyIcon")
                if listingData?.storyType == "1" {
                    imgVw.LoadImage(baseUrl:storyMediaURL, imageUrl: (listingData?.storyMedia ?? ""),placeHolder: "no-image")
                } else {
                    let url = URL(string:(storyMediaURL)+(listingData?.storyMedia ?? ""))!
                    imgVw.kf.setImage(with: AVAssetImageDataProvider(assetURL: url, seconds: 2),placeholder: UIImage(named: "no-image"))
                }
                playImgIcon.isHidden = listingData?.storyType == "2" ? false : true
            }
        }
    }
    
    
    var reactionListingData: GetMessageModelElement? {
        didSet {
            userImgVw.imageLoad2(imageUrl: imageURL ?? "")
            msgTypeIcon.image = UIImage(named: "reelIcon")
            reactionVw.isHidden = false
            msgBgVw.isHidden = true
            msgReactionVw.isHidden = (reactionListingData?.reactions?.count == 0 || reactionListingData?.reactions == nil) ? true : false
            msgReactionLbl.text = reactionListingData?.reactions?.map({$0.reaction ?? ""}).joined()
            playImgIcon.isHidden = reactionListingData?.mediaType == "2" ? false : true
            imgVw.LoadImage(baseUrl: reelMediaUrl, imageUrl: (reactionListingData?.mediaType == "1" ? reactionListingData?.media ?? "" : reactionListingData?.mediaThumbnail ?? ""),placeHolder: "no-image")
            reactionLbl.text =  reactionListingData?.message ?? ""
            let isoDate = Double(self.reactionListingData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            dateLbl.text = date.timeAgo()
            seenImgIcon.image = reactionListingData?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
        }
    }
    
    var reactionStoryListingData: GetMessageModelElement? {
        didSet {
            userImgVw.imageLoad2(imageUrl: imageURL ?? "")
            msgTypeIcon.image = UIImage(named: "storyIcon")
            reactionVw.isHidden = false
            msgBgVw.isHidden = true
            playImgIcon.isHidden = reactionStoryListingData?.storyType == "2" ? false : true
            msgReactionVw.isHidden = (reactionStoryListingData?.reactions?.count == 0 || reactionStoryListingData?.reactions == nil) ? true : false
            msgReactionLbl.text = reactionStoryListingData?.reactions?.map({$0.reaction ?? ""}).joined()
            if reactionStoryListingData?.storyType == "1" {
                imgVw.LoadImage(baseUrl:storyMediaURL, imageUrl: (reactionStoryListingData?.storyMedia ?? ""),placeHolder: "no-image")
            } else {
                let url = URL(string:(storyMediaURL)+(reactionStoryListingData?.storyMedia ?? ""))!
                imgVw.kf.setImage(with: AVAssetImageDataProvider(assetURL: url, seconds: 2),placeholder: UIImage(named: "no-image"))
            }
            reactionLbl.text =  reactionStoryListingData?.message ?? ""
            
            let isoDate = Double(self.reactionStoryListingData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            dateLbl.text = date.timeAgo()
            seenImgIcon.image = reactionStoryListingData?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
        }
    }
    
}
