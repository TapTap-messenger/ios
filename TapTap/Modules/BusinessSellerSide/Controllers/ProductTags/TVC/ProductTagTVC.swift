//
//  ProductTagTVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class ProductTagTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var lblProductTag: UILabel!
    @IBOutlet weak var lblPorductName: UILabel!
    @IBOutlet weak var lblBottomLable: UILabel!
    
    var listing : TagSearchBody? {
        didSet {
            lblPorductName.text = listing?.name ?? ""
            lblProductTag.text = listing?.tag ?? ""
            lblBottomLable.text = ""
        }
    }
}
