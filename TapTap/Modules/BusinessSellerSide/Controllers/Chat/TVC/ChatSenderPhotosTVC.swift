//
//  ChatSenderPhotosTVC.swift
//  TapTap
//
//  Created by cql136 on 16/08/22.
//

import UIKit
import Kingfisher

class ChatSenderPhotosTVC: UITableViewCell {

    //MARK:  -OUTLETS
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var imgPlay: UIImageView!
    @IBOutlet weak var reactionLbl: UILabel!
    @IBOutlet weak var reactionVw: UIView!
    @IBOutlet weak var userImgVw: UIImageView!
    
    var profileImgURL: String?
    //MARK: - LIFE CYCLE
    var listChatData : GetMessageModelElement?{
        didSet {
            if listChatData?.msgType == 7 {
                imgPlay.isHidden = false
                img.LoadImage(baseUrl: Socket_Image_Base_Url, imageUrl: (listChatData?.thumbnail ?? ""))
            } else {
                imgPlay.isHidden = true
                img.LoadImage(baseUrl: Socket_Image_Base_Url, imageUrl: (listChatData?.message ?? ""))
            }
            
            userImgVw.imageLoad2(imageUrl: self.profileImgURL ?? "")
            reactionVw.isHidden = (listChatData?.reactions?.count == 0 || listChatData?.reactions == nil) ? true : false
            reactionLbl.text = listChatData?.reactions?.map({$0.reaction ?? ""}).joined()
            let isoDate = Double(self.listChatData?.createdAt ?? 0)
            let date = Date(timeIntervalSince1970: TimeInterval(isoDate))
            lblDateTime.text = date.timeAgo()
        }
    }
}

