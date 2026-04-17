//
//  MessagesStory+Instruction.swift
//  TapTap
//
//  Created by cqlm2 on 01/01/26.
//

import Foundation
import Instructions
import UIKit

extension MessagesAndStoryProfileVC {
    
    func setUpInstruction(onSuccess: @escaping (() -> Void)) {
        coachMarksController.delegate = self
        coachMarksController.dataSource = self
        coachMarksController.animationDelegate = self
        coachMarksController.overlay.isUserInteractionEnabled = true
        coachMarksController.overlay.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        onSuccess()
    }
    
    func startInstruction() {
        coachMarksController.start(in: .window(over: self))
        UserDefaults.standard.set(true, forKey: "isShowInstruction")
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

extension MessagesAndStoryProfileVC: CoachMarksControllerDelegate, CoachMarksControllerDataSource , CoachMarksControllerAnimationDelegate {
    
    func numberOfCoachMarks(for coachMarksController: Instructions.CoachMarksController) -> Int {
        return 3
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkViewsAt index: Int, madeFrom coachMark: CoachMark
    ) -> (bodyView: (UIView & CoachMarkBodyView), arrowView: (UIView & CoachMarkArrowView)?) {
        
        let bodyView: (UIView & CoachMarkBodyView)
        switch index {
        case 0:
            let view: TutorialMyBubble = .loadFromNib()
            enforceWidth(view, width: 320)
            bodyView = view
            
        case 1:
            let view: TutorialSearchBubble = .loadFromNib()
            enforceWidth(view, width: UIScreen.main.bounds.width)
            bodyView = view
            
        case 2:
            let view: TutorialPublicBubble = .loadFromNib()
            enforceWidth(view, width: 320)
            bodyView = view
            
        default:
            let view: TutorialPublicBubble = .loadFromNib()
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
        case 0: targetView = groupSgmntInnerView
        case 1: targetView = searchVw
        case 2:
            targetView = groupSgmntInnerView
            self.setGroupButtons(button1: self.publicBubblesBtn, button2: self.myBubblesBtn)
        default: targetView = nil
        }
        let cornerRadius = targetView?.layer.cornerRadius ?? 20
        
        var coachMark = coachMarksController.helper.makeCoachMark(for: targetView)
        
        if index == 1, let searchView = searchVw, let extraView = groupCatCollVw {
            
            let searchFrame = searchView.convert(searchView.bounds, to: nil)
            let extraFrame = extraView.convert(extraView.bounds, to: nil)
            
            let searchPath = UIBezierPath(roundedRect: searchFrame, cornerRadius: searchView.layer.cornerRadius)
            let extraPath = UIBezierPath(roundedRect: extraFrame, cornerRadius: extraView.layer.cornerRadius)
            
            let combinedPath = UIBezierPath()
            combinedPath.append(extraPath)
            combinedPath.append(searchPath)
            combinedPath.usesEvenOddFillRule = true
            
            coachMark.cutoutPath = combinedPath
        } else if let targetView = targetView {
            
            let frame = targetView.convert(targetView.bounds, to: nil)
            let path = UIBezierPath(roundedRect: frame, cornerRadius: cornerRadius)
            coachMark.cutoutPath = path
        }
        
        coachMark.arrowOrientation = .bottom
        switch index {
        case 0 :
            coachMark.horizontalMargin = 20
            coachMark.maxWidth = 320
            if let view = groupSgmntInnerView {
                let frame = view.convert(view.bounds, to: nil)
                let centerX = frame.minX
                let offsetY = frame.minY
                coachMark.pointOfInterest = CGPoint(x: centerX, y: offsetY)
            }
        case 1 :
            coachMark.horizontalMargin = 0
            coachMark.maxWidth = UIScreen.main.bounds.width
            if let view = searchVw {
                let frame = view.convert(view.bounds, to: nil)
                let centerX = frame.minX
                let offsetY = frame.minY
                coachMark.pointOfInterest = CGPoint(x: centerX, y: offsetY)
            }
        default:
            coachMark.horizontalMargin = 20
            coachMark.maxWidth = 320
            if let view = groupSgmntInnerView {
                let frame = view.convert(view.bounds, to: nil)
                let x = frame.maxX
                let y = frame.minY
                coachMark.pointOfInterest = CGPoint(x: x, y: y)
            }
        }
        coachMark.gapBetweenCoachMarkAndCutoutPath = -30
        return coachMark
    }

    
    
    func coachMarksController(_ coachMarksController: Instructions.CoachMarksController, configureOrnamentsOfOverlay overlay: UIView) {
        overlayViewRef = overlay
    }
    
    
    func coachMarksController(_ coachMarksController: Instructions.CoachMarksController, didEndShowingBySkipping skipped: Bool) {
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, didShow coachMark: CoachMark, afterChanging change: ConfigurationChange, at index: Int) {
        addOverlayShadow(coachMark: coachMark)
    }
    
    func coachMarksController(
        _ coachMarksController: CoachMarksController,
        willHide coachMark: CoachMark,
        at index: Int
    ) {
        
        removeOverlayShadow()
    }
    
    
    func coachMarksController(_ coachMarksController: CoachMarksController,didHide coachMark: CoachMark, at index: Int) {
        if index == 2 {
            self.setGroupButtons(button1: self.myBubblesBtn, button2: self.publicBubblesBtn)
        }
    }
    
    func shouldHandleOverlayTap(in coachMarksController: CoachMarksController, at index: Int) -> Bool {
        return true
    }
    
    
}


extension UIView {
    static func loadFromNib<T: UIView>() -> T {
        let nib = UINib(nibName: String(describing: T.self), bundle: nil)
        return nib.instantiate(withOwner: nil, options: nil).first as! T
    }
}



