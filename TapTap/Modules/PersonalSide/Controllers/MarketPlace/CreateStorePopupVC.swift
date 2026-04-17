//
//  CreateStorePopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 25/07/24.
//

import UIKit

class CreateStorePopupVC: UIViewController {
    @IBOutlet weak var btnCreate: UIButton!
    @IBOutlet weak var btnNo: UIButton!
    
    var createStore : ((Bool)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let gradientlocation = UIImage.gradientImage(bounds: btnCreate.bounds, colors: [#colorLiteral(red: 0.9607843137, green: 0.2901960784, blue: 0.2823529412, alpha: 1),
#colorLiteral(red: 0.9607843137, green: 0.5098039216, blue: 0.1607843137, alpha: 1)])
         self.btnCreate.backgroundColor = UIColor(patternImage: gradientlocation)
    }

    @IBAction func btnCreateAction(_ sender: UIButton){
        self.dismiss(animated: true){
            self.createStore?(true)
        }
    }
    
    @IBAction func btnNoAction(_ sender: UIButton){
        self.dismiss(animated: true){
            self.createStore?(false)
        }
    }
}
