//
//  CustomView.swift
//  Sqimey
//
//  Created by apple on 27/06/19.
//  Copyright © 2019 apple. All rights reserved.
//

import UIKit
@IBDesignable

class CustomView: UIView {
    
    @IBInspectable var borderWidth3: CGFloat = 0.0{
        didSet{
            
            self.layer.borderWidth = borderWidth3
        }
    }
    
    @IBInspectable var borderColor3: UIColor = UIColor.clear {
        
        didSet {
            
            self.layer.borderColor = borderColor3.cgColor
        }
    }
    
    @IBInspectable public var isShadow: Bool = false
    @IBInspectable public var cornerRadius3: CGFloat = 2.5 {
        didSet {
            
            layer.cornerRadius = cornerRadius3
            
        }
    }
    
    @IBInspectable public var shadowColor3: UIColor = UIColor.black {
        didSet {
            
            layer.shadowColor = shadowColor3.cgColor
        }
    }
    
    @IBInspectable public var shadowOpacity3: Float = 0.5 {
        didSet {
            layer.shadowOpacity = shadowOpacity3
        }
    }
    
    @IBInspectable public var shadowOffset3: CGSize = CGSize(width: 0, height: 3) {
        didSet {
            layer.shadowOffset = shadowOffset3
        }
    }
    @IBInspectable public var shadowRadius3 : CGFloat = 3
    {
        didSet
        {
            layer.shadowRadius = shadowRadius3
        }
    }
    
    @IBInspectable public var masksToBounds : Bool = false
    {
        didSet
        {
            layer.masksToBounds = masksToBounds
        }
    }
    
    @IBInspectable public var clipsToBound : Bool = false
    {
        didSet
        {
            self.clipsToBounds = clipsToBound
        }
    }
    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
    }
    
    
    
}


@IBDesignable class ShadowView: UIView {
    
    @IBInspectable var borderWidth2: CGFloat = 0.0{
        didSet{
            
            self.layer.borderWidth = borderWidth2
        }
    }
    
    
    @IBInspectable var borderColor2: UIColor = UIColor.clear {
        
        didSet {
            
            self.layer.borderColor = borderColor2.cgColor
        }
    }
    
    @IBInspectable public var isShadow: Bool = false
    @IBInspectable public var cornerRadius2: CGFloat = 2.5 {
        didSet {
            
            layer.cornerRadius = cornerRadius2
            
        }
    }
    @IBInspectable public var shadowColor2: UIColor = UIColor.black {
        didSet {
            
            layer.shadowColor = shadowColor2.cgColor
        }
    }
    
    @IBInspectable public var shadowOpacity2: Float = 0.5 {
        didSet {
            layer.shadowOpacity = shadowOpacity2
        }
    }
    
    @IBInspectable public var shadowOffset2: CGSize = CGSize(width: 0, height: 3) {
        didSet {
            layer.shadowOffset = shadowOffset2
        }
    }
    @IBInspectable public var shadowRadius2 : CGFloat = 3
    {
        didSet
        {
            layer.shadowRadius = shadowRadius2
        }
    }
    
    @IBInspectable public var masksToBounds : Bool = false
    {
        didSet
        {
            layer.masksToBounds = masksToBounds
        }
    }
    
    @IBInspectable public var clipsToBound : Bool = false
    {
        didSet
        {
            self.clipsToBounds = clipsToBound
        }
    }

    @IBInspectable var shadowBlur: CGFloat {
        get {
            return layer.shadowRadius
        }
        set {
            layer.shadowRadius = newValue / 2.0
        }
    }
    
    @IBInspectable var shadowSpread: CGFloat = 0 {
        didSet {
            if shadowSpread == 0 {
                layer.shadowPath = nil
            } else {
                let dx = -shadowSpread
                let rect = bounds.insetBy(dx: dx, dy: dx)
                layer.shadowPath = UIBezierPath(rect: rect).cgPath
            }
        }
    }
}

@IBDesignable
class RoundUIView: UIView {
    
    @IBInspectable var borderColor1: UIColor = UIColor.white {
        didSet {
            self.layer.borderColor = borderColor1.cgColor
        }
    }
    
    @IBInspectable var borderWidth1: CGFloat = 2.0 {
        didSet {
            self.layer.borderWidth = borderWidth1
        }
    }
    
    @IBInspectable var cornerRadius1: CGFloat = 0.0 {
        didSet {
            self.layer.cornerRadius = cornerRadius1
        }
    }
    
    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
    }
    
    @IBInspectable public var isGradient : Bool = false{
        didSet{
            self.setNeedsDisplay()
        }
    }
    @IBInspectable public var isHorizontalGradient : Bool = true{
        didSet{
            self.setNeedsDisplay()
        }
    }
    @IBInspectable public var firstColor : UIColor = UIColor.orange{
        didSet{
            self.setNeedsDisplay()
        }
    }
    @IBInspectable public var secondColor : UIColor  = UIColor.yellow{
        didSet{
            self.setNeedsDisplay()
        }
    }
    lazy  var gradientLayer: CAGradientLayer = {
        return CAGradientLayer()
    }()
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
        
    }
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
    }
    func set(gradientColors firstColor:UIColor , secondColor:UIColor){
        self.firstColor = firstColor
        self.secondColor = secondColor
        self.setNeedsLayout()
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        if isGradient == true
        {
            gradientLayer.frame = self.bounds
            gradientLayer.colors = [firstColor.cgColor, secondColor.cgColor]
            if isHorizontalGradient{
                gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
                gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
            }
            self.layer.insertSublayer(gradientLayer, at: 0)
            //            self.layer.addSublayer(gradientLayer)
        }
        else{
            gradientLayer.removeFromSuperlayer()
        }
        self.setNeedsDisplay()
    }
}
