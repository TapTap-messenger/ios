//
//  GroupReqListTVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/09/25.
//

import UIKit

class GroupReqListTVC: UITableViewCell {

    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var btnAccept: UIButton!
    @IBOutlet weak var btnReject: UIButton!
    
    var listing: GroupRequestsBody? {
        didSet {
            userImgVw.imageLoad3(imageUrl: listing?.userImage ?? "")
            userNameLbl.text = listing?.username ?? appName
            let dateFormatterr = DateFormatter()
            dateFormatterr.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
            if let time =  dateFormatterr.date(from: listing?.createdAt ?? "") {
                timeLbl.text = time.timeAgo()
            } else {
                timeLbl.text = ""
            }
        }
    }
    

}
