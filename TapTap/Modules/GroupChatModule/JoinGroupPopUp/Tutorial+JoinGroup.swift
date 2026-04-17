//
//  Tutorial+JoinGroup.swift
//  TapTap
//
//  Created by cqlm2 on 02/02/26.
//

import Foundation
import Instructions
import UIKit

extension JoinGroupPopUpVC {
    
    func setUpInstruction(onSuccess: @escaping (() -> Void)) {
        coachMarksController.delegate = self
        coachMarksController.dataSource = self
        coachMarksController.overlay.isUserInteractionEnabled = true
        coachMarksController.overlay.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        onSuccess()
    }
    
    func startInstruction() {
        coachMarksController.start(in: .window(over: self))
        UserDefaults.standard.set(true, forKey: "isShowJoinGroupInstruction")
    }
    
    func stopInstruction() {
        coachMarksController.stop(immediately: true)
    }
    
    func enforceWidth(_ view: UIView, width: CGFloat) {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor.constraint(equalToConstant: width).isActive = true
    }

    
}

extension JoinGroupPopUpVC: CoachMarksControllerDelegate, CoachMarksControllerDataSource {
    
    
    func numberOfCoachMarks(for coachMarksController: Instructions.CoachMarksController) -> Int {
        return 1
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkViewsAt index: Int, madeFrom coachMark: CoachMark
    ) -> (bodyView: (UIView & CoachMarkBodyView), arrowView: (UIView & CoachMarkArrowView)?) {
        
        let bodyView: (UIView & CoachMarkBodyView)
        
        let view: TutorialJoinGroup = .loadFromNib()
        enforceWidth(view, width: 350)
        bodyView = view
        
        let coachViews = coachMarksController.helper.makeDefaultCoachViews(withArrow: false, arrowOrientation: coachMark.arrowOrientation)
        
        let arrowView = coachViews.arrowView
        
        return (bodyView, arrowView)
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkAt index: Int ) -> CoachMark {
        
        let cornerRadius = self.bgVw?.layer.cornerRadius ?? 20
        var coachMark = coachMarksController.helper.makeCoachMark(for: self.bgVw)
        
        if let targetView = self.bgVw {
            
            let frame = targetView.convert(targetView.bounds, to: nil)
            let path = UIBezierPath(roundedRect: frame, cornerRadius: cornerRadius)
            coachMark.cutoutPath = path
        }
        
        coachMark.arrowOrientation = .bottom
        return coachMark
    }
    
    func shouldHandleOverlayTap(in coachMarksController: CoachMarksController, at index: Int) -> Bool {
        return true
    }
    
}

