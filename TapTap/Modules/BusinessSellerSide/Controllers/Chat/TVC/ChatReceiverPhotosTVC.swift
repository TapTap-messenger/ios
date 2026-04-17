//
//  ChatReceiverPhotosTVC.swift
//  TapTap
//
//  Created by cql136 on 16/08/22.
//

import UIKit
import Kingfisher

class ChatReceiverPhotosTVC: UITableViewCell {
    
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var imgPlay: UIImageView!
    @IBOutlet weak var seenImgVw: UIImageView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    
    var listChatData : GetMessageModelElement?{
        didSet {
            reactionVw.isHidden = (listChatData?.reactions?.count == 0 || listChatData?.reactions == nil ) ? true : false
            reactionLbl.text = listChatData?.reactions?.map({$0.reaction ?? ""}).joined()
            if listChatData?.msgType == 7 {
                imgPlay.isHidden = false
                img.LoadImage(baseUrl: Socket_Image_Base_Url, imageUrl: (listChatData?.thumbnail ?? ""))
            } else {
                imgPlay.isHidden = true
                img.LoadImage(baseUrl: Socket_Image_Base_Url, imageUrl: (listChatData?.message ?? ""))
            }
            userImgVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
            seenImgVw.image = listChatData?.readStatus == 1 ? UIImage(named: "newread") : UIImage(named: "Newunread")
            let isoDate = Double(self.listChatData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: isoDate)
            lblDate.text = date.timeAgo()
            
        }
        
    }

}
