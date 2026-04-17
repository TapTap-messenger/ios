//
//  AddRatePopupVC.swift
//  TapTap
//
//  Created by cql136 on 06/09/22.
//

import UIKit

class AddRatePopupVC: UIViewController {
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    //MARK: - ACTION
    @IBAction func btnExit(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
    @IBAction func btnRate(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
}
