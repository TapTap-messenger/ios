//
//  PopUpSales.swift
//  TapTap
//
//  Created by cql199 on 24/08/22.
//

import UIKit

class PopUpSales: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var tfEmail: CustomTextField!
    
    //MARK: - VARIABLES
    var email = String()
    
    //MARK: - VIEW LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        tfEmail.text = email
    }
    
    //MARK: - FUNCTION touchesBegan
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnAction(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
}
