//
//  SimilarProductsTVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit

class SimilarProductsTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblRecommended: UILabel!
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var btnEdit: UIButton!
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
