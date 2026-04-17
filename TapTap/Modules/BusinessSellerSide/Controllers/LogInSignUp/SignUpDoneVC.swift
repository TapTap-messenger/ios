//
//  SignUpDoneVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit

class SignUpDoneVC: UIViewController {
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        startSpinningAnimation()
    }
    
    //MARK: - ACTION
    @IBAction func btnContinue(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "UploadInfoVC") as! UploadInfoVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    func startSpinningAnimation() {
         // Create a rotation animation
         let rotationAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
         rotationAnimation.toValue = NSNumber(value: Double.pi * 2) // 360 degrees in radians
         rotationAnimation.duration = 2.0 // You can adjust the duration as needed
         rotationAnimation.isCumulative = true
         rotationAnimation.repeatCount = Float.greatestFiniteMagnitude
     }
}
