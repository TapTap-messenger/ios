//
//  Instruction+TabHome.swift
//  TapTap
//
//  Created by cqlm2 on 30/01/26.
//

import Foundation
import Instructions
import UIKit

extension TabHomeVC {
    
    func setUpInstruction(onSuccess: @escaping (() -> Void)) {
        coachMarksController.delegate = self
        coachMarksController.dataSource = self
        coachMarksController.animationDelegate = self
        coachMarksController.overlay.isUserInteractionEnabled = true
        coachMarksController.overlay.backgroundColor = UIColor.black.withAlphaComponent(0.9)
        onSuccess()
    }
    
    func startInstruction() {
        coachMarksController.start(in: .window(over: self))
        UserDefaults.standard.set(true, forKey: "isShowHomeInstruction")
    }
    
    func stopInstruction() {
        coachMarksController.stop(immediately: true)
    }
    
    func enforceWidth(_ view: UIView, width: CGFloat) {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor.constraint(equalToConstant: width).isActive = true
    }

    func addOverlayShadow(coachMark: CoachMark) {
        guard
            let overlayView = overlayViewRef,
            let cutoutPath = coachMark.cutoutPath
        else { return }

        //Glow layer (casts shadow)
        let glowLayer = CALayer()
        glowLayer.frame = overlayView.bounds
        glowLayer.shadowPath = cutoutPath.cgPath
        glowLayer.shadowColor = AppColors.yellowNew.value.cgColor
        glowLayer.shadowOpacity = 0.9
        glowLayer.shadowRadius = 30
        glowLayer.shadowOffset = .zero

        // Mask to hide inner glow
        let maskPath = UIBezierPath(rect: overlayView.bounds)
        maskPath.append(cutoutPath)
        maskPath.usesEvenOddFillRule = true

        let maskLayer = CAShapeLayer()
        maskLayer.frame = overlayView.bounds
        maskLayer.path = maskPath.cgPath
        maskLayer.fillRule = .evenOdd
        maskLayer.fillColor = UIColor.black.cgColor

        glowLayer.mask = maskLayer

        overlayView.layer.addSublayer(glowLayer)
        highlightGlowLayer = glowLayer
    }

    func removeOverlayShadow() {
        highlightGlowLayer?.removeFromSuperlayer()
        highlightGlowLayer = nil
    }
    
}

extension TabHomeVC: CoachMarksControllerDelegate, CoachMarksControllerDataSource , CoachMarksControllerAnimationDelegate {
    
    func numberOfCoachMarks(for coachMarksController: Instructions.CoachMarksController) -> Int {
        return 3
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkViewsAt index: Int, madeFrom coachMark: CoachMark) -> (bodyView: (UIView & CoachMarkBodyView), arrowView: (UIView & CoachMarkArrowView)?) {
        
        let bodyView: (UIView & CoachMarkBodyView)
       
       if index == 0 {
            let view: TutorialPublicTrends = .loadFromNib()
            enforceWidth(view, width: 320)
            bodyView = view
       } else if index == 1 {
            let view: TutorialPrivateShows = .loadFromNib()
            enforceWidth(view, width: 320)
            bodyView = view
       } else {
           let view: TutorialAddPost = .loadFromNib()
           enforceWidth(view, width: 320)
           bodyView = view
       }
        
        let coachViews = coachMarksController.helper.makeDefaultCoachViews(withArrow: false, arrowOrientation: coachMark.arrowOrientation)
        
        let arrowView = coachViews.arrowView
        
        return (bodyView, arrowView)
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkAt index: Int ) -> CoachMark {
        
        let targetView: UIView?
        
        switch index {
        case 0:
            targetView = publicTrendVw
        case 1:
            targetView = privateShowVw
            self.setButtonUI(activeBtn: self.btnShows, activeVw: self.privateShowVw, inActiveBtn: self.btnPublicVideo,inActiveVw: self.publicTrendVw)
        case 2:
            targetView = addPostBtn
        default: targetView = nil
        }
        
        let cornerRadius = targetView?.layer.cornerRadius ?? 20
        
        var coachMark = coachMarksController.helper.makeCoachMark(for: targetView)
        
           if let targetView = targetView {
            
            let frame = targetView.convert(targetView.bounds, to: nil)
            let path = UIBezierPath(roundedRect: frame, cornerRadius: cornerRadius)
            coachMark.cutoutPath = path
        }
        
        coachMark.arrowOrientation = .bottom
        coachMark.horizontalMargin = 8
        coachMark.maxWidth = 320
        
        switch index {
        case 0 :
            if let view = publicTrendVw {
                let frame = view.convert(view.bounds, to: nil)
                let x = frame.maxX
                let y = frame.minY
                coachMark.pointOfInterest = CGPoint(x: x, y: y)
            }
            
        case 1 :
            if let view = privateShowVw {
                let frame = view.convert(view.bounds, to: nil)
                let centerX = frame.minX
                let offsetY = frame.minY
                coachMark.pointOfInterest = CGPoint(x: centerX, y: offsetY)
            }
            
        default:
            if let view = addPostBtn {
                let frame = view.convert(view.bounds, to: nil)
                let centerX = frame.minX
                let offsetY = frame.minY
                coachMark.pointOfInterest = CGPoint(x: centerX, y: offsetY)
            }
        }
        coachMark.gapBetweenCoachMarkAndCutoutPath = -30
        return coachMark
    }

   func coachMarksController(_ coachMarksController: Instructions.CoachMarksController, configureOrnamentsOfOverlay overlay: UIView) {
        overlayViewRef = overlay
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, didShow coachMark: CoachMark, afterChanging change: ConfigurationChange, at index: Int) {
        addOverlayShadow(coachMark: coachMark)
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, willHide coachMark: CoachMark,
        at index: Int) {
        removeOverlayShadow()
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController,didHide coachMark: CoachMark, at index: Int) {
        if index == 1 {
            self.setButtonUI(activeBtn: self.btnPublicVideo,activeVw: self.publicTrendVw, inActiveBtn: self.btnShows,inActiveVw: self.privateShowVw)
        }
    }
    
    func shouldHandleOverlayTap(in coachMarksController: CoachMarksController, at index: Int) -> Bool {
        return true
    }
    
}
