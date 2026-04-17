//
//  MessagesStoryCVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit

class MessagesStoryCVC: UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var btnAdd: UIButton!
    @IBOutlet weak var storyProfileImage: UIImageView!
    @IBOutlet weak var backViewOnImageView: UIView!
    @IBOutlet weak var storyLable: UILabel!
    
    //MARK: - VARIABLES
    var callBackbtn : (()->())?

    
    func addStoryBorder(storyCount: Int, color: UIColor) {
        let radius = backViewOnImageView.bounds.width / 2
        let borderWidth: CGFloat = 1.5
        let segmentAngle = CGFloat(2 * CGFloat.pi) / CGFloat(storyCount)
        
        backViewOnImageView.layer.sublayers?
            .compactMap { $0 as? CAShapeLayer }
            .forEach {
                $0.removeFromSuperlayer()
                print("addStoryBorder removeFromSuperlayer")
            }

        
        for i in 0..<storyCount {
            let startAngle = CGFloat(i) * segmentAngle - CGFloat.pi / 2
            let endAngle = storyCount == 1 ? (startAngle + segmentAngle) : (startAngle + segmentAngle - 0.3)
            
            let path = UIBezierPath(arcCenter: CGPoint(x: self.backViewOnImageView.bounds.midX, y: self.backViewOnImageView.bounds.midY),
                                    radius: radius - borderWidth / 2,
                                    startAngle: startAngle,
                                    endAngle: endAngle,
                                    clockwise: true)
            let segmentLayer = CAShapeLayer()
            segmentLayer.path = path.cgPath
            segmentLayer.strokeColor = color.cgColor
            segmentLayer.lineWidth = borderWidth
            segmentLayer.fillColor = UIColor.clear.cgColor
            self.backViewOnImageView.layer.addSublayer(segmentLayer)
        }
        
    }
    
    
    //MARK: - ACTINO
    @IBAction func btnAddAction(_ sender: UIButton) {
        callBackbtn?()
    }
}
