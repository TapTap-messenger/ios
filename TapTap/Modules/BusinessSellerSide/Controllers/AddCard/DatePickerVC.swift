//
//  DatePickerVC.swift
//  Buddies
//
//  Created by cqlapple on 31/03/1944 Saka.
//

import UIKit

class DatePickerVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var datePickr: UIDatePicker!
    
    //MARK: - VARIABLES
    var callBack : ((Date)->())?
    
    //MARK: - VIEW LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    //MARK: - ACTION
    @IBAction func doneBtn(_ sender: UIButton) {
        self.callBack?(datePickr.date)
        self.dismiss(animated: false, completion: nil)
    }
}
