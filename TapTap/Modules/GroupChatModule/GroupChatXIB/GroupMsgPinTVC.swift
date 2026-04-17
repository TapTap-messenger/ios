//
//  GroupMsgPinTVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/10/25.
//

import UIKit

class GroupMsgPinTVC: UITableViewCell {

    @IBOutlet weak var msgLbl: UILabel!
    
    
    var pinListing: GroupMessageEntity? {
        didSet {
            switch pinListing?.messageType {
            case 1: msgLbl.text = pinListing?.message ?? ""
            case 2: msgLbl.text = "\u{2B12} Photo"
            case 3: msgLbl.text = "\u{25B6} Video"
            case 4: msgLbl.text = "\u{266A} Audio"
            case 5: msgLbl.text = "📄 Document"
            default: msgLbl.text = "-"
            }
        }
    }
}
