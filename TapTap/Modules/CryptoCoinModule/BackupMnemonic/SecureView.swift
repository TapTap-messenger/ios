//
//  SecureView.swift
//  TapTap
//
//  Created by cqlm2 on 08/09/25.
//

import Foundation
import UIKit

class SecureView: UIView {
 
    private var blurView: UIVisualEffectView?
 
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear   // ✅ transparent until needed
               isUserInteractionEnabled = false
               setupCaptureDetection()
    }
 
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCaptureDetection()
    }
 
    private func setupCaptureDetection() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenCaptureChanged),
            name: UIScreen.capturedDidChangeNotification,
            object: nil
        )
    }
 
    @objc private func screenCaptureChanged() {
        if UIScreen.main.isCaptured {
            applyBlur()
        } else {
            removeBlur()
        }
    }
 
    private func applyBlur() {
        guard blurView == nil else { return }
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.frame = bounds
        blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(blur)
        blurView = blur
    }
 
    private func removeBlur() {
        blurView?.removeFromSuperview()
        blurView = nil
    }
}





