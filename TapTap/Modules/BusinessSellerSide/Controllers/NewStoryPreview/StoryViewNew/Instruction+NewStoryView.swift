//
//  Instruction+NewStoryView.swift
//  TapTap
//
//  Created by cqlm2 on 02/02/26.
//

import Foundation
import Instructions
import UIKit


extension NewStoryViewVC {
    
    func setUpInstruction() {
        coachMarksController.delegate = self
        coachMarksController.dataSource = self
        coachMarksController.animationDelegate = self
        coachMarksController.overlay.isUserInteractionEnabled = true
        
        coachMarksController.overlay.backgroundColor = UIColor.black.withAlphaComponent(0.8)
    }
    
    func startInstruction() {
        coachMarksController.start(in: .window(over: self))
    }
    
    func stopInstruction() {
        coachMarksController.stop(immediately: true)
    }
    
    func enforceWidth(_ view: UIView, width: CGFloat) {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor.constraint(equalToConstant: width).isActive = true
    }
    
    
    func tryShowInstruction(cell: NewStoryViewCVC) {
        
        instructionWorkItem?.cancel()
        
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
          
            guard !UserDefaults.standard.bool(forKey: "didShowInstructionWithStory") else { return }
            
            UserDefaults.standard.set(true, forKey: "didShowInstructionWithStory")
            self.startStoryInstruction(on: cell)
        }
        
        
        instructionWorkItem = workItem
        
        // Delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: workItem)
    }
    
    func startStoryInstruction(on cell: NewStoryViewCVC) {
        coachMarksController.stop(immediately: true)
        coachTargetView = (cell.commentVw, cell.txtFldBgVw, cell.btnReaction, cell.btnShareStory)
        coachMarksController.start(in: .window(over: self))
    }
    
    
}

extension NewStoryViewVC: CoachMarksControllerDelegate, CoachMarksControllerDataSource , CoachMarksControllerAnimationDelegate {
    
    func numberOfCoachMarks(for coachMarksController: Instructions.CoachMarksController) -> Int {
        return 1
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkViewsAt index: Int, madeFrom coachMark: CoachMark
    ) -> (bodyView: (UIView & CoachMarkBodyView), arrowView: (UIView & CoachMarkArrowView)?) {
        
        let bodyView: (UIView & CoachMarkBodyView)
       
      
            let view: TutorialViewStory = .loadFromNib()
            enforceWidth(view, width: UIScreen.main.bounds.width)
            bodyView = view
       
        
        let coachViews = coachMarksController.helper.makeDefaultCoachViews(withArrow: false, arrowOrientation: coachMark.arrowOrientation)
        
        let arrowView = coachViews.arrowView
        
        return (bodyView, arrowView)
    }
    
    func coachMarksController(_ coachMarksController: CoachMarksController, coachMarkAt index: Int ) -> CoachMark {
      
        var coachMark = coachMarksController.helper.makeCoachMark(for: coachTargetView.0)
        
        if let tfbg = coachTargetView.1, let heart = coachTargetView.2, let req = coachTargetView.3 {
            
            let tfbgFrame = tfbg.convert(tfbg.bounds, to: nil)
            let heartFrame = heart.convert(heart.bounds, to: nil)
            let reqFrame = req.convert(req.bounds, to: nil)
            
            let tfbgPath = UIBezierPath(roundedRect: tfbgFrame, cornerRadius: tfbg.layer.cornerRadius)
            let heartPath = UIBezierPath(roundedRect: heartFrame, cornerRadius: heart.layer.cornerRadius)
            let reqPath = UIBezierPath(roundedRect: reqFrame, cornerRadius: req.layer.cornerRadius)
            
            
            let combinedPath = UIBezierPath()
            combinedPath.append(tfbgPath)
            combinedPath.append(heartPath)
            combinedPath.append(reqPath)
            combinedPath.usesEvenOddFillRule = true
            
            coachMark.cutoutPath = combinedPath
            
        }
        
        coachMark.maxWidth = UIScreen.main.bounds.width
        coachMark.arrowOrientation = .bottom
        
        return coachMark
    }
    
    func shouldHandleOverlayTap(in coachMarksController: CoachMarksController, at index: Int) -> Bool {
        return true
    }
    
}


