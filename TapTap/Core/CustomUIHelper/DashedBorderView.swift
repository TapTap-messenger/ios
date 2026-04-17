//
//  DashedBorderView.swift
//  TapTap
//
//  Created by cqlm2 on 18/07/25.
//

import Foundation
import UIKit

class DashedBorderView: UIView {
    
    @IBInspectable var corner_Radius: CGFloat = 4
    @IBInspectable var border_Color: UIColor = UIColor.black
    @IBInspectable var dashPaintedSize: Int = 2
    @IBInspectable var dashUnpaintedSize: Int = 2
    
    let dashedBorder = CAShapeLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        //custom initialization
        self.layer.addSublayer(dashedBorder)
        applyDashBorder()
    }
    
    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)
        applyDashBorder()
    }
    
    func applyDashBorder() {
        dashedBorder.strokeColor = border_Color.cgColor
        dashedBorder.lineDashPattern = [NSNumber(value: dashPaintedSize), NSNumber(value: dashUnpaintedSize)]
        dashedBorder.fillColor = nil
        dashedBorder.cornerRadius = corner_Radius
        dashedBorder.path = UIBezierPath(roundedRect: self.bounds, cornerRadius: corner_Radius).cgPath
        dashedBorder.frame = self.bounds
    }
}
