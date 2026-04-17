//
//  TutorialPublicBubble.swift
//  TapTap
//
//  Created by cqlm2 on 05/01/26.
//

import UIKit
import Instructions

class TutorialPublicBubble: UIView, CoachMarkBodyView {
    var nextControl: UIControl?
    
    var highlightArrowDelegate: (any Instructions.CoachMarkBodyHighlightArrowDelegate)?
    
}
