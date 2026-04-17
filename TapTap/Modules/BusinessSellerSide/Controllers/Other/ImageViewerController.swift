//
//  ImageViewerController.swift
//  Time2WashUser
//
//  Created by cqlios12 on 26/10/23.
//

import UIKit

class ImageViewerController: UIViewController {
    
    @IBOutlet weak var selectIVM: UIImageView!
    @IBOutlet weak var cancelBtn: UIButton!
    
    var image = UIImage()
    
    override func viewDidLoad(){
        super.viewDidLoad()
        selectIVM.image = image
        selectIVM.isUserInteractionEnabled = true
        selectIVM.enableZoom()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        cancelBtn.isHidden = false
    }
    
    @IBAction func dismissBtnAction(_ sender: Any) {
        cancelBtn.isHidden = true
        self.dismiss(animated:true)
    }
    
}


extension UIImageView {
  func enableZoom() {
    let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(startZooming(_:)))
    isUserInteractionEnabled = true
    addGestureRecognizer(pinchGesture)
  }

  @objc
  private func startZooming(_ sender: UIPinchGestureRecognizer) {
    let scaleResult = sender.view?.transform.scaledBy(x: sender.scale, y: sender.scale)
    guard let scale = scaleResult, scale.a > 1, scale.d > 1 else { return }
    sender.view?.transform = scale
    sender.scale = 1
  }
}
