//
//  ShopDetailsGenerallyVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit
import DropDown
//import CountryPickerView
class ShopDetailsGenerallyVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfPostCode: CustomTextField!
    @IBOutlet weak var tfPhoneNumber: CustomTextField!
    @IBOutlet weak var tfShopName: CustomTextField!
    @IBOutlet weak var textFieldDisscr: UITextView!
    @IBOutlet weak var deilveryTF: CustomTextField!
    @IBOutlet weak var cancellationTF: CustomTextField!
    @IBOutlet weak var returnPeriodTF: CustomTextField!
    @IBOutlet weak var regionTF: CustomTextField!
    @IBOutlet weak var countryTF: CustomTextField!
    
    //MARK: - VARIABLES
    let dropDown = DropDown()
    //    var countryPickerView = CountryPickerView()
    private var viewModel = AddShopDetailsViewModel()
    private var dataList = AddGeneralShopDetailsModelBody()
    private var countriesListViewModel = GetCountriesViewModel()
    private var countriesList : [String] = []
    private var stateName : [String] = []
    private var stateCode : [String] = []
    private var stateCodeString = String()
    private var deliveryType : Int?
    private var viewModelget = GetallShopDetailsAndProductViewModel()
    private var listData : ShopDetailModelBody?
    var callBack : ((Int)->())?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - FUNCTION
    func setup() {
        deilveryTF.delegate = self
        cancellationTF.delegate = self
        returnPeriodTF.delegate = self
        regionTF.delegate = self
        countryTF.delegate = self
        tfPhoneNumber.delegate = self
        getCountriesApiCall()
        //        getCounriesCodeApiCall()
        getApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnSaveAction(_ sender: UIButton) {
        self.view.endEditing(true)
        apiAddShopDetail()
    }
    @IBAction func btnCountryPicker(_ sender: UIButton) {
        self.view.endEditing(true)
        //setupButton()
        let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "CountryListingVC") as? CountryListingVC else {
            return
        }
        vc.callBack = { [weak self] countryName in
            self?.countryTF.text = countryName
            if let index = self?.countriesList.firstIndex(where: {$0 == countryName}){
                self?.stateCodeString = self?.stateCode[index] ?? ""
                print(self?.stateCode[index] ?? "")
                self?.getCounriesCodeApiCall()
            }
        }
        vc.countriesList = self.countriesList
        vc.selectedCountry = countryTF.text ?? ""
        vc.modalPresentationStyle = .popover
        if let popover = vc.popoverPresentationController {
            vc.modalTransitionStyle = .crossDissolve
            let viewForSource = sender as UIView
            popover.permittedArrowDirections = .up
            popover.sourceView = viewForSource
            popover.sourceRect = viewForSource.bounds
            vc.preferredContentSize = CGSizeMake(viewForSource.frame.size.width, CGFloat(self.countriesList.count * 40))
            popover.delegate = self
            self.present(vc, animated: true)
        }
    }
  
    //MARK: - FUNCTION
    private func setupButton(){
        let dropDown = DropDown()
        dropDown.dataSource = countriesList
        dropDown.anchorView = countryTF
        dropDown.width = countryTF.frame.width
        dropDown.bottomOffset = CGPoint(x: 0, y: (countryTF as AnyObject).frame.size.height)
        dropDown.show()
        dropDown.direction = .bottom
        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard let _ = self else { return }
            self?.countryTF.text = "\(item)"
            self?.stateCodeString = self?.stateCode[index] ?? ""
            self?.getCounriesCodeApiCall()
        }
    }
}

//MARK: - UITextFieldDelegate
extension ShopDetailsGenerallyVC:UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        switch textField {
        case  tfPhoneNumber:
            return range.location < 12
        default:
            return true
        }
    }
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == returnPeriodTF {
            self.view.endEditing(true)
            dropDown.dataSource = ["14 days","1 month","3 months","6 months","1 year","2 year"]
            dropDown.anchorView = returnPeriodTF
            dropDown.width = returnPeriodTF.frame.width
            dropDown.bottomOffset = CGPoint(x:0, y:(returnPeriodTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.returnPeriodTF.text = "\(item)"
            }
            return false
        }
        else  if textField == cancellationTF {
            self.view.endEditing(true)
            dropDown.dataSource = ["never","14 days"]
            dropDown.anchorView = cancellationTF
            dropDown.width = cancellationTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (cancellationTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.cancellationTF.text = "\(item)"
            }
            return false
        }
        else  if textField == deilveryTF {
            self.view.endEditing(true)
            dropDown.dataSource = ["Pickup","Delivery"]
            dropDown.anchorView = deilveryTF
            dropDown.width = deilveryTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (deilveryTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.deilveryTF.text = "\(item)"
                self?.deliveryType = index + 1
            }
            return false
        }
        else if textField == regionTF {
            self.view.endEditing(true)
            let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "CountryListingVC") as? CountryListingVC else {
                return false
            }
            vc.callBack = { [weak self] countryName in
                self?.regionTF.text = countryName
            }
            vc.countriesList = self.stateName
            vc.selectedCountry = regionTF.text ?? ""
            vc.modalPresentationStyle = .popover
            if let popover = vc.popoverPresentationController {
                popover.permittedArrowDirections = .up
                popover.sourceView = regionTF
                popover.sourceRect = regionTF.bounds
                vc.preferredContentSize = CGSizeMake(regionTF.frame.size.width, CGFloat(self.stateName.count * 40))
                popover.delegate = self
                self.present(vc, animated: true)
            }
//            dropDown.dataSource = stateName
//            dropDown.anchorView = regionTF
//            dropDown.width = regionTF.frame.width
//            dropDown.bottomOffset = CGPoint(x: 0, y: (regionTF as AnyObject).frame.size.height)
//            dropDown.show()
//            dropDown.direction = .bottom
//            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
//                guard let _ = self else { return }
//                self?.regionTF.text = "\(item)"
//            }
         
            return false
        }
        return true
    }
}

//MARK: - API'S
extension ShopDetailsGenerallyVC {
    private func apiAddShopDetail(){
        if let id = self.listData?.shopDetail?.id {
            viewModel.addShopDetail(isEdit:true,id: id,name: tfShopName.text ?? "", phone: tfPhoneNumber.text ?? "", country: countryTF.text ?? "", region: regionTF.text ?? "", postCode: tfPostCode.text ?? "", returnPeriod: returnPeriodTF.text ?? "", cancellationPeriod: cancellationTF.text ?? "", deliveryType: self.deliveryType?.description ?? "1", description: textFieldDisscr.text ?? "") { data in
                self.callBack?(data?.id ?? 0)
                self.dataList = data ??  AddGeneralShopDetailsModelBody()
            }
        } else {
            viewModel.addShopDetail(isEdit: false,name: tfShopName.text ?? "", phone: tfPhoneNumber.text ?? "", country: countryTF.text ?? "", region: regionTF.text ?? "", postCode: tfPostCode.text ?? "", returnPeriod: returnPeriodTF.text ?? "", cancellationPeriod: cancellationTF.text ?? "", deliveryType: self.deliveryType?.description ?? "1", description: textFieldDisscr.text ?? "") { data in
                self.callBack?(data?.id ?? 0)
                self.dataList = data ??  AddGeneralShopDetailsModelBody()
            }
        }
        
        
    }
    private func getCountriesApiCall(){
        countriesListViewModel.getCountriesApi(zone:"") { data in
            if let countries = data {
                for i in countries {
                    self.stateCode.append(i.code ?? "")
                    self.countriesList.append(i.country ?? "")
                }}
        }
    }
    private func getCounriesCodeApiCall(){
        print(stateCodeString)
        self.stateName.removeAll()
        countriesListViewModel.getStateApi(country_code:stateCodeString ) { data in
            if let stateNames = data {
                for i in stateNames {
                    self.stateName.append(i.name ?? "")
                }
                self.regionTF.text = nil
                print(self.stateName)}}
    }
    
    //set data on fields
    private func getApiCall(){
        viewModelget.getShopDelail(vendorId:Store.userDetails?.id ?? 0) { data in
            self.listData = data ?? ShopDetailModelBody()
            self.tfShopName.text = data?.shopDetail?.name ?? ""
            self.tfPhoneNumber.text = data?.shopDetail?.phone ?? ""
            self.countryTF.text = data?.shopDetail?.country ?? ""
            self.regionTF.text = data?.shopDetail?.region ?? ""
            self.tfPostCode.text = data?.shopDetail?.postCode ?? ""
            self.returnPeriodTF.text = data?.shopDetail?.returnPeriod ?? ""
            self.cancellationTF.text = data?.shopDetail?.cancellationPeriod ?? ""
            self.deilveryTF.text = data?.shopDetail?.deliveryType == 0 ? "Pickup" : "Delivery"
            self.textFieldDisscr.text = data?.shopDetail?.description ?? ""
            
        }
    }
}

extension ShopDetailsGenerallyVC: UIPopoverPresentationControllerDelegate {
        func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
            return .none
        }
    }
