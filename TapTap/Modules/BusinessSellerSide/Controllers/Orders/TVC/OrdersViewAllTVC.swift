//
//  OrdersViewAllTVC.swift
//  TapTap
//
//  Created by cqlm2 on 10/01/24.
//

import UIKit

class OrdersViewAllTVC: UITableViewCell {

    @IBOutlet weak var orderNolbl : UILabel!
    @IBOutlet weak var orderDatelbl : UILabel!
    @IBOutlet weak var customerNamelbl : UILabel!
    @IBOutlet weak var orderAmountlbl : UILabel!

    
    var listing : OrderListingModelBody?{
        didSet {
            orderNolbl.text = listing?.orderNo ?? ""
            orderDatelbl.text = listing?.deliveryDate ?? ""
            customerNamelbl.text = listing?.customer?.name ?? ""
            orderAmountlbl.text = listing?.netAmount ?? ""
        }
    }
    
}
