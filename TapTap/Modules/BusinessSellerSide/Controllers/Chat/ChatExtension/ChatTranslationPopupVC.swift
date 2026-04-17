//
//  ChatTranslationPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 25/07/25.
//

import UIKit
import GrowingTextView

class ChatTranslationPopupVC: UIViewController {

    @IBOutlet weak var txtVw: GrowingTextView!
    var translatedText = String()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        txtVw.text = translatedText
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }

}
