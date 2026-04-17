//
//  CreateShippingProfileVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit
import DropDown
import SkeletonView
class CreateShippingProfileVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var regionTF: UITextView!
    @IBOutlet weak var zoneTF : CustomTextField!
    @IBOutlet weak var profileNameTF: CustomTextField!
    @IBOutlet weak var countryTF: UITextView!
    @IBOutlet weak var radioBtnPrice: UIButton!
    @IBOutlet weak var radioBtnWidth: UIButton!
    @IBOutlet weak var minWeightTF: CustomTextField!
    @IBOutlet weak var tfRateName: CustomTextField!
    @IBOutlet weak var maxWeightTF: CustomTextField!
    @IBOutlet weak var tfCost: CustomTextField!
    @IBOutlet weak var lblMin: UILabel!
    @IBOutlet weak var lblMax: UILabel!
    @IBOutlet weak var backLogo: UIButton!
    @IBOutlet weak var addDeliveryTF: CustomTextField!
    @IBOutlet weak var dropDownFirst: UIImageView!
    @IBOutlet weak var dropDownSec: UIImageView!
    @IBOutlet weak var dropDownTher: UIImageView!
    
    //MARK: - VARIABLES
    enum ScreenType {
        case addNew
        case edit
    }
    let dropDown = DropDown()
    private var viewModel = ShippingProfileViewModel()
    private var getRegionState = GetCountriesViewModel()
    private var stateModel = [CountryStateModelBody]()
    private var stateNames: [String] = []
    private var isSelected = true
    var isFrom = ScreenType.addNew
    var editBody : GetShippingProfileModelBody?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        zoneTF.delegate = self
        regionTF.delegate = self
        regionTF.isUserInteractionEnabled = true
        radioBtnPrice.setImage(UIImage(named: "circle_ic"), for: .normal)
        radioBtnWidth.setImage(UIImage(named: "ic_circlefill"), for: .normal)
        minWeightTF.keyboardType = .numberPad
        maxWeightTF.keyboardType = .numberPad
        if isFrom == .edit {
            setUpEditData()
        }
    }
    
    private func setUpEditData(){

        self.profileNameTF.text = editBody?.fname ?? ""
        self.zoneTF.text = editBody?.zone ?? ""
        countryTF.text = editBody?.country ?? ""
        self.regionTF.text = editBody?.state ?? ""
        tfRateName.text = editBody?.rateName
        self.tfCost.text = editBody?.cost ?? ""
        self.addDeliveryTF.text = editBody?.deliveryOption?.compactMap({$0.option ?? ""}).joined(separator: ",")
        if editBody?.minPrice == "" {
            isSelected = true
            lblMin.text = "min Weight(Kg)"
            lblMax.text = "max Weight(Kg)"
            radioBtnPrice.setImage(UIImage(named: "circle_ic"), for: .normal)
            radioBtnWidth.setImage(UIImage(named: "ic_circlefill"), for: .normal)
            minWeightTF.text = editBody?.minWeight ?? ""
            maxWeightTF.text = editBody?.maxWeight ?? ""
        } else {
            isSelected = false
            lblMin.text = "Min Price"
            lblMax.text = "Max Price"
            radioBtnWidth.setImage(UIImage(named: "circle_ic"), for: .normal)
            radioBtnPrice.setImage(UIImage(named: "ic_circlefill"), for: .normal)
            minWeightTF.text = editBody?.minPrice ?? ""
            maxWeightTF.text = editBody?.maxPrice ?? ""
        }
        
    }
   
    //MARK: - ACTION
    @IBAction func btnBAck(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnSave(_ sender: UIButton) {
        if isSelected {
            postShippingMaxWight()
        }
        else {
            postShippingMaxPrice()
        }
    }
    @IBAction func btnItemWidth(_ sender: UIButton) {
        isSelected = true
        lblMin.text = "min Weight(Kg)"
        lblMax.text = "max Weight(Kg)"
        radioBtnPrice.setImage(UIImage(named: "circle_ic"), for: .normal)
        radioBtnWidth.setImage(UIImage(named: "ic_circlefill"), for: .normal)
    }
    @IBAction func btnItemPrice(_ sender: UIButton) {
        isSelected = false
        lblMin.text = "Min Price"
        lblMax.text = "Max Price"
        radioBtnWidth.setImage(UIImage(named: "circle_ic"), for: .normal)
        radioBtnPrice.setImage(UIImage(named: "ic_circlefill"), for: .normal)
    }
    @IBAction func btnShowRegion(_ sender: UIButton) {
        if  self.stateNames.count > 0 {
            let vc  = self.storyboard?.instantiateViewController(withIdentifier: "CountryStateVC") as! CountryStateVC
            vc.countryCode = self.stateNames
            vc.callBackState = { data in
                self.regionTF.text = data
            }
            vc.modalPresentationStyle = .overFullScreen
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    @IBAction func btnShowCountries(_ sender: UIButton) {
        if self.zoneTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select zone",comment: ""))
        } else {
            let stry = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "CountryVC") as? CountryVC else {
                return
            }
            vc.modalPresentationStyle = .popover
            vc.zone =  self.zoneTF.text ?? ""
            vc.selectedCountries = self.countryTF.text?.isEmpty == true ? [] : self.countryTF.text?.components(separatedBy: ",") ?? []
            vc.callBack = { countryName,countryCode in
                self.countryTF.text = countryName.map({$0}).joined(separator: ",")
                self.getSatat(code: countryCode)
            }
            
            if let popover = vc.popoverPresentationController {
                popover.permittedArrowDirections = .up
                popover.sourceView = countryTF
                popover.sourceRect = countryTF.bounds
              //  vc.preferredContentSize = CGSizeMake(countryTF.frame.size.width, CGFloat(200))
                popover.delegate = self
                self.present(vc, animated: true)
            }
        }
    }
    
}

//MARK: - ExtensionsUITextFieldDelegate
extension CreateShippingProfileVC:UITextFieldDelegate,UITextViewDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == zoneTF {
            dropDown.dataSource = ["Africa","Antarctica", "Asia","Europe","Oceania","South America","North "]
            dropDown.anchorView = zoneTF
            dropDown.width = zoneTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (zoneTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.zoneTF.text = "\(item)"
                self?.countryTF.text = ""
                self?.regionTF.text = ""
            }
            return false
        }
        return true
    }
}

//MARK: - API'S
extension CreateShippingProfileVC {
    private func postShippingMaxPrice(){
        let isEdit = isFrom == .edit ? true : false
        viewModel.addShippingProfileWithmax_priceApi(isEdit:isEdit,id: editBody?.id ?? 0,fname:self.profileNameTF.text ?? "", zone: self.zoneTF.text ?? "", country: countryTF.text ?? "", countryCode: 91, state: self.regionTF.text ?? "", rate_name: tfRateName.text ?? "", cost: self.tfCost.text ?? "", min_price: minWeightTF.text ?? "", max_price: maxWeightTF.text ?? "", deliveryOption: addDeliveryTF.text ?? "") {
            CommonUtilities.shared.showAlertSingleAction(message: NSLocalizedString("Please add your Tax Category after that continue with adding New Product",comment: "")) { okTapped in
                let stryBoard = UIStoryboard(name: "Main", bundle: nil)
                let vc = stryBoard.instantiateViewController(withIdentifier: "AddTaxCategoryVC") as! AddTaxCategoryVC
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    private func postShippingMaxWight() {
        let isEdit = isFrom == .edit ? true : false
        viewModel.addShippingProfileWithmax_weightApi(isEdit:isEdit,id: editBody?.id ?? 0,fname: self.profileNameTF.text ?? "", zone: self.zoneTF.text ?? "", country:  countryTF.text ?? "", countryCode: 91, state: self.regionTF.text ?? "", rate_name: tfRateName.text ?? "", cost:  self.tfCost.text ?? "", min_weight:  minWeightTF.text ?? "", max_weight: maxWeightTF.text ?? "", deliveryOption: addDeliveryTF.text ?? "") {
            CommonUtilities.shared.showAlertSingleAction(message: NSLocalizedString("Please add your Tax Category after that continue with adding New Product",comment: "")) { okTapped in
                let stryBoard = UIStoryboard(name: "Main", bundle: nil)
                let vc = stryBoard.instantiateViewController(withIdentifier: "AddTaxCategoryVC") as! AddTaxCategoryVC
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    private func getSatat(code:String){
        getRegionState.getStateApi(country_code: code) { data in
            self.regionTF.hideSkeleton()
            self.stateModel = data ?? [CountryStateModelBody]()
            for i in self.stateModel {
                if let stateNames = i.name {
                    self.stateNames.append(stateNames)
                }
            }
        }
    }
    

    
    
    func setDarkModelayout() {
        if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
            dropDownFirst.tintColor = .white
            dropDownSec.tintColor = .white
            dropDownTher.tintColor = .white
        } else {
            backLogo.tintColor = .black
            dropDownFirst.tintColor = .black
            dropDownSec.tintColor = .black
            dropDownTher.tintColor = .black
        }
    }
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
            dropDownFirst.tintColor = .white
            dropDownSec.tintColor = .white
            dropDownTher.tintColor = .white
        } else {
            backLogo.tintColor = .black
            dropDownFirst.tintColor = .black
            dropDownSec.tintColor = .black
            dropDownTher.tintColor = .black
        }
    }
}

extension CreateShippingProfileVC: UIPopoverPresentationControllerDelegate {
        func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
            return .none
        }
    }
