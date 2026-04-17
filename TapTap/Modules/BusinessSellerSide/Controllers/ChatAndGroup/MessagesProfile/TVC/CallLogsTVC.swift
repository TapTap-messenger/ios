//
//  CallLogsTVC.swift
//  TapTap
//
//  Created by cqlm2 on 14/06/24.
//

import UIKit

class CallLogsTVC: UITableViewCell {

    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var callDateLbl: UILabel!
    @IBOutlet weak var callTypeLbl: UILabel!
    @IBOutlet weak var callTypeImgVw: UIImageView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        userImgVw.contentMode = .scaleAspectFill
    }
    
    
    var callLogListing: CallLogsModel?{
        didSet {
            let dateFormatterr = DateFormatter()
            dateFormatterr.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
            if let time =  dateFormatterr.date(from: callLogListing?.createdAt ?? "") {
                callDateLbl.text = time.timeAgo()
            }
            
            if callLogListing?.callType == 1 {
                callTypeImgVw.image = (callLogListing?.senderID == Store.userDetails?.id) ? UIImage(named: "call-out") :  UIImage(named: "call-in")
            } else {
                callTypeImgVw.image = (callLogListing?.senderID == Store.userDetails?.id) ? UIImage(named: "video-call-out") :  UIImage(named: "video-call-in")
            }
            
            
            
            if callLogListing?.senderID == Store.userDetails?.id {
                callTypeLbl.text = NSLocalizedString("Outgoing", comment: "")
                userNameLbl.text = callLogListing?.receiverName ?? ""
                userImgVw.LoadImage(baseUrl: userImageURL, imageUrl: callLogListing?.receiverImage ?? "")
            } else {
                callTypeLbl.text = NSLocalizedString("Incoming", comment: "")
                userNameLbl.text = callLogListing?.senderName ?? ""
                userImgVw.LoadImage(baseUrl: userImageURL, imageUrl: callLogListing?.senderImage ?? "")
            }
        }
    }
}
