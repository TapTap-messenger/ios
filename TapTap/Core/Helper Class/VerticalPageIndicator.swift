//
//  VerticalPageIndicator.swift
//  TapTap
//
//  Created by cqlm2 on 30/10/25.
//

import Foundation
import UIKit

class VerticalPageIndicator: UIView {
    var numberOfPages: Int = 0 { didSet { setupDots() } }
    var currentPage: Int = 0 { didSet { updateDots() } }
    private var dots: [UIView] = []

    private func setupDots() {
        dots.forEach { $0.removeFromSuperview() }
        dots.removeAll()

        for i in 0..<numberOfPages {
            let dot = UIView()
            dot.backgroundColor = i == currentPage ? AppColors.yellowNew.value : .lightGray
            dot.layer.cornerRadius = 3
            addSubview(dot)
            dots.append(dot)
        }
        setNeedsLayout()
    }

    private func updateDots() {
        for (i, dot) in dots.enumerated() {
            dot.backgroundColor = i == currentPage ? AppColors.yellowNew.value : .lightGray
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let dotSize: CGFloat = 6
        let spacing: CGFloat = 6
        let totalHeight = CGFloat(numberOfPages) * dotSize + CGFloat(numberOfPages - 1) * spacing
        let startY = (bounds.height - totalHeight) / 2

        for (index, dot) in dots.enumerated() {
            let y = startY + CGFloat(index) * (dotSize + spacing)
            dot.frame = CGRect(
                x: (bounds.width - dotSize) / 2,
                y: y,
                width: dotSize,
                height: dotSize
            )
        }
    }
}

