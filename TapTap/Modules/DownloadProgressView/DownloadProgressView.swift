//
//  DownloadProgressView.swift
//  TapTap
//
//  Created by cqlm2 on 11/02/26.
//

import UIKit

final class DownloadProgressView: UIView {
    
    @IBOutlet weak var progressVw: UIProgressView!
    @IBOutlet weak var progresslbl: UILabel!
    
    
    static func loadFromNib() -> DownloadProgressView {
        let nib = UINib(nibName: "DownloadProgressView", bundle: nil)
        return nib.instantiate(withOwner: nil, options: nil).first as! DownloadProgressView
    }
    
    func update(progress: Float) {
        progressVw.progress = progress
        progresslbl.text = "\(Int(progress * 100))%"
    }
    
}
