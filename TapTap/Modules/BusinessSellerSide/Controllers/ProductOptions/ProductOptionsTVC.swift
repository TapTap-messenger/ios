//
//  ProductOptionsTVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class ProductOptionsTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblHeader: UILabel!
    @IBOutlet weak var colorView: UIView!
    @IBOutlet weak var lblColor: UILabel!
    @IBOutlet weak var lblSize: UILabel!
    @IBOutlet weak var lblType: UILabel!
    @IBOutlet weak var lblProductProperties: UILabel!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
