//
//  TokenListTVC.swift
//  TapTap
//
//  Created by cqlm2 on 15/01/25.
//

import UIKit


class TokenListTVC: UITableViewCell {
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var tokenNameLbl: UILabel!
    @IBOutlet weak var coinCurrentRateLbl: UILabel!
    @IBOutlet weak var tokenChangeLbl: UILabel!
    @IBOutlet weak var coinBalanceLbl: UILabel!
    @IBOutlet weak var graphImg: UIImageView!
    
    var listing : TokenListModel? {
        didSet {
            imgVw.image = UIImage(named: listing?.coinImg ?? "")
            tokenNameLbl.text = listing?.coinName ?? ""
            coinCurrentRateLbl.text = (listing?.coinsWalletBalance ?? "")
            coinBalanceLbl.text = "\(listing?.coinName ?? "") . $\(listing?.currentRate ?? "0") "
            tokenChangeLbl.text = (listing?.change?.contains("-") == true) ? "\(listing?.change ?? "0")" : "+\(listing?.change ?? "0")"
            tokenChangeLbl.textColor = (listing?.change?.contains("-") == true) ? #colorLiteral(red: 0.9176470588, green: 0.07843137255, blue: 0.1843137255, alpha: 1) : #colorLiteral(red: 0.05490196078, green: 1, blue: 0.03529411765, alpha: 1)
            graphImg.image = (listing?.change?.contains("-") == true) ? UIImage(named: "lowGraph") : UIImage(named: "highGraph")
        }
    }

}
