//
//  ShopDetailPickUpAdressVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class ShopDetailPickUpAdressVC: UIViewController,UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfFirstName: CustomTextField!
    @IBOutlet weak var tfPhoneNumber: CustomTextField!
    @IBOutlet weak var tfLatName: CustomTextField!
    @IBOutlet weak var tfShopNumber: CustomTextField!
    @IBOutlet weak var tfShopAddress: CustomTextField!
    @IBOutlet weak var tfCity: CustomTextField!
    @IBOutlet weak var tfState: CustomTextField!
    @IBOutlet weak var tfCountry: CustomTextField!
    @IBOutlet weak var tfZipCode: CustomTextField!
    
    //MARK: - VARIABLES
    private var viewModel = AddShopDetailsViewModel()
    private var viewModelget = GetallShopDetailsAndProductViewModel()
    private var listData =  ShopDetailModelBody()
    var callBack : (()->())?
    var shopId : Int?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        getApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnSaveActino(_ sender: UIButton) {
        apiCall()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        tfLatName.delegate = self
        tfFirstName.delegate = self
        tfPhoneNumber.delegate = self
        tfShopNumber.delegate = self
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        switch textField{
        case  tfFirstName:
            return range.location < 22
        case tfLatName :
            return range.location < 22
        case tfPhoneNumber:
            return range.location < 12
        case tfShopNumber:
            return range.location < 22
        default:
            return true
        }
    }
}

//MARK: - API's
extension ShopDetailPickUpAdressVC {
    private func apiCall() {
        viewModel.pickupAddressPostApi(id: self.shopId ?? 0, first_name: tfFirstName.text ?? "", last_name: tfLatName.text ?? "", phone_number: tfPhoneNumber.text ?? "", shop_address: tfShopAddress.text ?? "", shop_number: tfShopNumber.text ?? "" , state: tfState.text ?? "", city: tfCity.text ?? "", zipCode: Int(tfZipCode.text ?? "") ?? 0, country2: tfCountry.text ?? "") {
            self.callBack?()
        }
    }
    
    //set data on fields
    private func getApiCall(){
        viewModelget.getShopDelail(vendorId: Store.userDetails?.id ?? 0) { data in
            self.listData = data ?? ShopDetailModelBody()
            self.tfFirstName.text = data?.shopDetail?.firstName ?? ""
            self.tfLatName.text = data?.shopDetail?.lastName ?? ""
            self.tfPhoneNumber.text = data?.shopDetail?.phoneNumber ?? ""
            self.tfShopNumber.text = data?.shopDetail?.shopNumber ?? ""
            self.tfShopAddress.text = data?.shopDetail?.shopAddress ?? ""
            self.tfState.text = data?.shopDetail?.state ?? ""
            self.tfCity.text = data?.shopDetail?.city ?? ""
            self.tfZipCode.text = data?.shopDetail?.zipCode ?? ""
            self.tfCountry.text = data?.shopDetail?.country ?? ""
        }
    }
}
