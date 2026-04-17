//
//  OrdersTVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class OrdersTVC: UITableViewCell {

    //MARK: - OUTLETS
    @IBOutlet weak var lblOrderNumber: UILabel!
    @IBOutlet weak var btnPending: UIButton!
    @IBOutlet weak var imgPending: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var statuslbl: UILabel!
    @IBOutlet weak var colorLblStatus: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblStatus: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var completeView: UIView!
    @IBOutlet weak var lblComplete: UILabel!
    @IBOutlet weak var lblStaticStatus: UILabel!
    @IBOutlet weak var lblDeliveredBy: UILabel!
    @IBOutlet weak var lblDeliveryDays: UILabel!
    @IBOutlet weak var btnDeliveryDays: UIButton!
    @IBOutlet weak var deliveryDaysVw: UIView!
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
