//
//  TaxCategoriesTVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class TaxCategoriesTVC: UITableViewCell {

    //MARK: - OULETS
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var productNameLbl: UILabel!
    @IBOutlet weak var taxPercentageLbl: UILabel!
    @IBOutlet weak var texTypeLbl: UILabel!
    @IBOutlet weak var productCategory: UILabel!
    @IBOutlet weak var btnDelete: UIButton!
    
    //MARK: - VARIABELS
    var callBackDelete : (()->())?
    
    //MARK: - OUTLETS
    override func awakeFromNib() {
        super.awakeFromNib()

    }
    
    //MARK: - Action
    @IBAction func btnDeleteAction(_ sender: UIButton) {
        callBackDelete?()
    }
}
