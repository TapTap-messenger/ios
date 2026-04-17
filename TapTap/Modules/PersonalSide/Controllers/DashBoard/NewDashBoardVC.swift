//
//  NewDashBoardVC.swift
//  TapTap
//
//  Created by cqlm2 on 13/05/25.
//

import UIKit

class NewDashBoardVC: UIViewController {
    
    @IBOutlet weak var nameLbl: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        nameLbl.text = "Hello, \(Store.userDetails?.username ?? appName)"
    }
    @IBAction func showSideMenu(_ sender: UIButton){
        showSellerMenu()
    }
}
