//
//  InitalSetupVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit
import DropDown
class InitalSetupVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var subCategoriesTF: CustomTextField!
    @IBOutlet weak var productCategoriesTF: CustomTextField!
    @IBOutlet weak var nameTF: CustomTextField!
    @IBOutlet weak var brandNameTF: CustomTextField!
    @IBOutlet weak var productTypeTF: CustomTextField!
    @IBOutlet weak var taxCatTF: CustomTextField!
    @IBOutlet weak var minimumSalesPriceTF: CustomTextField!
    @IBOutlet weak var descriptionTF: CustomTextField!
    @IBOutlet weak var provisionRateTF: CustomTextField!
    @IBOutlet weak var deliveryTypeTF: CustomTextField!
    @IBOutlet weak var deliveryDaysTF: CustomTextField!
    @IBOutlet weak var shippingTypeTF: CustomTextField!
    @IBOutlet weak var shippingCountryTF: CustomTextField!
    @IBOutlet weak var deliveryDaysVw: UIView!
    @IBOutlet weak var shippingTypeVw: UIView!
    @IBOutlet weak var shippingCountryVw: UIView!
    
    //MARK: - VARIABLES
    let dropDown = DropDown()
    private  var productTypeArray = [1,2]
    private var productTypeInt = Int()
    var productBody : GetProductListingModelBody?
    lazy var taxViewModel = TaxCatViewModel()
    private var catViewModel = UserSelectCategoryModel()
    private var catListData =  [SelectedCategory]()
    private var catString = [String]()
    private var catIdsArray = [Int]()
    private var subCatString = [String]()
    private var subCatIdsArray = [Int]()
    private var taxCatString = [String]()
    private var taxCatIdsArray = [Int]()
    private var catId = Int()
    var callBack : (()->())?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - FUNCTION
    private func setup() {
        showPrefilledData()
        subCategoriesTF.delegate = self
        productTypeTF.delegate = self
        taxCatTF.delegate = self
        deliveryTypeTF.delegate = self
        productCategoriesTF.delegate = self
        shippingTypeTF.delegate = self
        shippingCountryTF.delegate = self
        minimumSalesPriceTF.keyboardType = .numberPad
        provisionRateTF.keyboardType = .numberPad
        catApiCall(categoryId: "")
        
    }
    
    //MARK: - ACTION
    @IBAction func btnNextAction(_ sender: UIButton) {
        if validateInitialStep(){
            AddProductSingleTon.shared.initialComplete = true
            AddProductSingleTon.shared.name = nameTF.text
            AddProductSingleTon.shared.brandName = brandNameTF.text
            AddProductSingleTon.shared.productcategories = productCategoriesTF.text
            AddProductSingleTon.shared.productSubCategories = subCategoriesTF.text
            AddProductSingleTon.shared.taxcategory = self.taxCatTF.text
            AddProductSingleTon.shared.description = descriptionTF.text
            AddProductSingleTon.shared.provisionRate = provisionRateTF.text
            AddProductSingleTon.shared.provision = provisionRateTF.text
            AddProductSingleTon.shared.productTypeName = productTypeTF.text
            AddProductSingleTon.shared.mrp = (minimumSalesPriceTF.text ?? "0")
            AddProductSingleTon.shared.deliveryDays = deliveryDaysTF.text ?? ""
            self.callBack?()
        }
        
    }
    
    func showPrefilledData(){
        if let body = productBody {
            AddProductSingleTon.shared.initialComplete = true
            productTypeTF.text = body.productType == 1 ? "Physical" : "Digital"
            nameTF.text = body.name ?? ""
            subCategoriesTF.text = body.subCategoryName ?? ""
            brandNameTF.text = body.brandName ?? ""
            productCategoriesTF.text = body.categoryName ?? ""
            taxCatTF.text =  body.taxcategory ?? ""
            descriptionTF.text = body.description ?? ""
            provisionRateTF.text = body.provision?.description ?? "0"
            minimumSalesPriceTF.text  = body.netamount?.description ?? ""
            
            AddProductSingleTon.shared.productSubCategoriesId = body.subCategoryID ?? 0
            AddProductSingleTon.shared.productType = body.productType ?? 1
            AddProductSingleTon.shared.productCategoriesId = body.categoryID ?? 0
            AddProductSingleTon.shared.name = nameTF.text
            AddProductSingleTon.shared.brandName = brandNameTF.text
            AddProductSingleTon.shared.productcategories = productCategoriesTF.text
            AddProductSingleTon.shared.productSubCategories = subCategoriesTF.text
            AddProductSingleTon.shared.taxcategory = self.taxCatTF.text
            AddProductSingleTon.shared.description = descriptionTF.text
            AddProductSingleTon.shared.provisionRate = provisionRateTF.text
            AddProductSingleTon.shared.provision = provisionRateTF.text
            AddProductSingleTon.shared.productTypeName = productTypeTF.text
            AddProductSingleTon.shared.mrp = (minimumSalesPriceTF.text ?? "")
            AddProductSingleTon.shared.deliveryDays = deliveryDaysTF.text ?? ""
            
            
        } else {
            productTypeTF.text = AddProductSingleTon.shared.productTypeName
            subCategoriesTF.text = AddProductSingleTon.shared.productSubCategories
            nameTF.text =  AddProductSingleTon.shared.name
            brandNameTF.text = AddProductSingleTon.shared.brandName
            productCategoriesTF.text = AddProductSingleTon.shared.productcategories
            taxCatTF.text =  AddProductSingleTon.shared.taxcategory
            descriptionTF.text = AddProductSingleTon.shared.description
            provisionRateTF.text = AddProductSingleTon.shared.provisionRate
            minimumSalesPriceTF.text  = AddProductSingleTon.shared.mrp?.description
        }
        
        
    }
    
    func validateInitialStep() -> Bool{
        if nameTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductName.rawValue, comment: ""))
            return false
        }
        
        if productTypeTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductType.rawValue, comment: ""))
            return false
        }
        
        if brandNameTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidBrandName.rawValue, comment: ""))
            return false
        }
        
        if productCategoriesTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductCategory.rawValue, comment: ""))
            return false
        }
        
        if subCategoriesTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductSubCategory.rawValue, comment: ""))
            return false
        }
        
        if taxCatTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidTaxCategory.rawValue, comment: ""))
            return false
        }
        
        if minimumSalesPriceTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidSalePrice.rawValue, comment: ""))
            return false
        }
        
        if descriptionTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDescription.rawValue, comment: ""))
            return false
        }
        
        if provisionRateTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProvisionRate.rawValue, comment: ""))
            return false
        }
        
        return true
    }
    
}

//MARK: - ExtensionsUITextFieldDelegate
extension InitalSetupVC:UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == subCategoriesTF {
            dropDown.dataSource = subCatString
            dropDown.anchorView = subCategoriesTF
            dropDown.width = subCategoriesTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (subCategoriesTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.subCategoriesTF.text = item
                AddProductSingleTon.shared.productSubCategoriesId = self?.subCatIdsArray[index]
            }
            return false
        }
        else  if textField == productTypeTF {
            dropDown.dataSource = ["Physical","Digital"]
            dropDown.anchorView = productTypeTF
            dropDown.width = productTypeTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (productTypeTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                self?.productTypeInt =  self?.productTypeArray[index] ?? 0
                AddProductSingleTon.shared.productType =  self?.productTypeInt
                guard let _ = self else { return }
                self?.productTypeTF.text = item
            }
            return false
        }
        else  if textField == productCategoriesTF {
            dropDown.dataSource = catString
            dropDown.anchorView = productCategoriesTF
            dropDown.width = productCategoriesTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (productCategoriesTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                self?.catId = self?.catIdsArray[index] ?? 0
                guard let _ = self else { return }
                self?.productCategoriesTF.text = item
                self?.subCategoriesTF.text = ""
                AddProductSingleTon.shared.productCategoriesId = self?.catIdsArray[index]
                self?.catApiCall(categoryId: String(self?.catId ?? 0))
                self?.taxCategoryAPI()
            }
            return false
        }else if textField == taxCatTF {
            dropDown.dataSource = self.taxCatString
            dropDown.anchorView = taxCatTF
            dropDown.width = taxCatTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (taxCatTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                self?.taxCatTF.text = self?.taxCatString[index]
            }
            return false
        }else if textField == deliveryTypeTF {
            dropDown.dataSource = ["Pickup","Delivery"]
            dropDown.anchorView = deliveryTypeTF
            dropDown.width = deliveryTypeTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (deliveryTypeTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                self?.deliveryTypeTF.text = item
                AddProductSingleTon.shared.deliverytype = index + 1
                self?.shippingCountryVw.isHidden = index == 0
                self?.deliveryDaysVw.isHidden = index == 0 ? true : false
                self?.shippingTypeVw.isHidden = index == 0 ? true : false
            }
            return false
        }else if textField == shippingTypeTF {
            dropDown.dataSource = ["Paid","Free"]
            dropDown.anchorView = shippingTypeTF
            dropDown.width = shippingTypeTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (shippingTypeTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                self?.shippingTypeTF.text = item
                AddProductSingleTon.shared.shippingType = item
                self?.shippingCountryTF.text = ""
                self?.shippingCountryVw.isHidden = index == 0 ? true : false
            }
            return false
        }else if textField == shippingCountryTF {
            catViewModel.shippingCountriesListAPI { resp in
                let dropDown = DropDown()
                dropDown.dataSource = resp?.map({$0.country ?? "" }) ?? []
                dropDown.anchorView = self.shippingCountryTF
               dropDown.width = self.shippingCountryTF.frame.width
                dropDown.bottomOffset = CGPoint(x: 0, y: (self.shippingCountryTF as AnyObject).frame.size.height)
                dropDown.show()
                dropDown.direction = .bottom
                dropDown.multiSelectionAction = { (index, item) in
                    AddProductSingleTon.shared.shippingCountries = item.joined(separator: ",")
                    self.shippingCountryTF.text = item.joined(separator: ",")
                }
            }
            
            return false
        }
        return true
    }
}

//MARK: - API'S
extension InitalSetupVC {
    
    private func taxCategoryAPI(){
        taxViewModel.taxListApi { resp in
            self.taxCatString.removeAll()
            self.taxCatIdsArray.removeAll()
            self.taxCatString = resp?.filter({$0.productCategoryName == self.productCategoriesTF.text}).map({$0.taxCategoryName ?? ""}) ?? []
            self.taxCatIdsArray = resp?.filter({$0.productCategoryName == self.productCategoriesTF.text}).map({$0.taxCategoryID ?? 0}) ?? []
        }
    }
    
    
    private func catApiCall(categoryId:String) {
        catViewModel.selectCategoryApi(categoryId: categoryId) { data in
            self.catListData = data ?? []
            
            if categoryId == "" {
                self.catString = data?.compactMap({$0.name ?? ""}) ?? []
                self.catIdsArray = data?.compactMap({$0.id ?? 0}) ?? []
            } else {
                self.subCatString = data?.compactMap({$0.name ?? ""}) ?? []
                self.subCatIdsArray = data?.compactMap({$0.id ?? 0}) ?? []
            }

        }
    }
}
