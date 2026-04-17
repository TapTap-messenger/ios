//
//  CallLogsReceiverTVC.swift
//  TapTap
//
//  Created by cqlm2 on 23/03/26.
//

import UIKit

class CallLogsReceiverTVC: UITableViewCell {

    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var callTypeImgVw: UIImageView!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var callTypeLbl: UILabel!
    @IBOutlet weak var callDurationLbl: UILabel!
    
    var userImgURL: String?

    var listing: OneToOneChat? {
        didSet {
            guard let listing = listing else { return }

            // Time
            let timestamp = Double(listing.timestamp)
            let date = Date(timeIntervalSince1970: timestamp)
            timeLbl.text = date.timeAgo()

            // Image
            userImgVw.imageLoad3(imageUrl: userImgURL ?? "")

            // Parse Call JSON
            guard let data = listing.message?.data(using: .utf8),
                  let callLog = try? JSONDecoder().decode(CallLog.self, from: data) else {
                print(" CALL_LOG_UI JSON parse failed")
                return
            }

            //  Extract values
            let callType = callLog.call_type
            let status = callLog.status
            let duration = callLog.duration
            let direction = callLog.direction

          
//            let iconName: String = {
//                switch (callType, direction) {
//                case ("video", "incoming"): return "videoIncoming"
//                case ("video", _): return "videoOutgoing"
//                case ("audio", "incoming"): return "phoneIncoming"
//                default: return "phoneOutGoing"
//                }
//            }()

            let iconName = callType == "video" ? "videoIncoming" : "phoneIncoming"
            
            callTypeImgVw.image = UIImage(named: iconName)
           
            if status == "missed" {
                callTypeLbl.text = "Missed \(callType) call"
                callDurationLbl.text = "No answer"
                return
            }

            let formattedTime = formatCallDuration(duration)

            callTypeLbl.text = "\(callType.capitalized) call"
            callDurationLbl.text = formattedTime

            
        }
    }
}

struct CallLog: Codable {
    let call_type: String
    let status: String
    let duration: Int
    let direction: String
}
