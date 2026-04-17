//
//  SalesShopDetailsVC.swift
//  TapTap
//
//  Created by cql199 on 24/08/22.
//

import UIKit

class SalesShopDetailsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblPhonenumber: UILabel!
    @IBOutlet weak var lblPinCode: UILabel!
    @IBOutlet weak var lblCountryName: UILabel!
    @IBOutlet weak var lblCityName: UILabel!
    @IBOutlet weak var lblShopLink: UILabel!
    @IBOutlet weak var lblShopText: UILabel!
    @IBOutlet weak var lblShopTitle: UILabel!
    @IBOutlet weak var lblStreetAddress: UILabel!
    
    //MARK: - VARIABLES
    private var viewModel = GetallShopDetailsAndProductViewModel()
    private var listData =  ShopDetailModelBody()
    
    //MARK: - ACTION
    override func viewDidLoad() {
        super.viewDidLoad()
        apiCall()
    }
}

//MARK: - API'S
extension SalesShopDetailsVC {
    private func apiCall(){
        viewModel.getShopDelail(vendorId: publicVernderID) { data in
            self.lblShopTitle.text = data?.shopDetail?.description ?? ""
            self.lblStreetAddress.text = data?.shopDetail?.name ?? ""
            self.lblCityName.text = data?.shopDetail?.city ?? ""
            self.lblCountryName.text = data?.shopDetail?.country ?? ""
            self.lblPinCode.text = data?.shopDetail?.zipCode ?? ""
            self.lblPhonenumber.text = data?.shopDetail?.contact ?? ""
        }
    }
}
