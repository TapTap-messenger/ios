//
//  DurationVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit
import DropDown

class DurationVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productConditionTF: CustomTextField!
    @IBOutlet weak var codTF: CustomTextField!
    @IBOutlet weak var deiliveryTypeTF: CustomTextField!
    @IBOutlet weak var tfQuantity: UITextField!
    //MARK: - VARIABLES
    let dropDown = DropDown()
    var productBody : GetProductListingModelBody?
    lazy var viewModelPostData = ProductDetailsOrListViewModel()
    var callBack : (()->())?
    //MARK: - LIFE CYCE
    override func viewDidLoad() {
        super.viewDidLoad()
        productConditionTF.delegate = self
        codTF.delegate = self
        deiliveryTypeTF.delegate = self
        setUpPreFilledData()
    }
    
    
    func setUpPreFilledData(){
        
        if let body = productBody{
            tfQuantity.text = body.quantity?.description ?? "0"
            productConditionTF.text = body.productcondition ?? ""
            if let cod = body.isavailablecod {
                codTF.text = cod == 0 ? "No" : "Yes"
            }
            deiliveryTypeTF.text = body.deliverytype ?? ""
            AddProductSingleTon.shared.isavailablecod = codTF.text == "No" ? 0 : 1
            AddProductSingleTon.shared.deliveryType = deiliveryTypeTF.text
            AddProductSingleTon.shared.productcondition = productConditionTF.text
        } else {
            tfQuantity.text = AddProductSingleTon.shared.quantity
            productConditionTF.text = AddProductSingleTon.shared.productcondition
            if let cod = AddProductSingleTon.shared.isavailablecod {
                codTF.text = cod == 0 ? "No" : "Yes"
            }
            deiliveryTypeTF.text = AddProductSingleTon.shared.deliveryType
        }
    }
    
    func validateDuration() -> Bool {
        if tfQuantity.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidQuantity.rawValue, comment: ""))
            return false
        }
        if productConditionTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductCondition.rawValue, comment: ""))
            return false
        }
        if codTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductCOD.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    //MARK: - ACTION
    @IBAction func btnSaveAction(_ sender: UIButton) {
        if validateDuration() {
            postProductiApiCall()
        }
    }
}

//MARK: - ExtensionsUITextFieldDelegate
extension DurationVC:UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == productConditionTF {
            dropDown.dataSource = ["New","Old","Regime"]
            dropDown.anchorView = productConditionTF
            dropDown.width = productConditionTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (productConditionTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.productConditionTF.text = "\(item) "
                AddProductSingleTon.shared.productcondition = item
            }
            return false
        } else if textField == codTF {
            dropDown.dataSource = ["Yes","No"]
            dropDown.anchorView = codTF
            dropDown.width = codTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (codTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.codTF.text = "\(item)"
                AddProductSingleTon.shared.isavailablecod = item == "No" ? 0 : 1
            }
            return false
        } else if textField == deiliveryTypeTF {
            dropDown.dataSource = ["Pickup","Delivery"]
            dropDown.anchorView = deiliveryTypeTF
            dropDown.width = deiliveryTypeTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (deiliveryTypeTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                AddProductSingleTon.shared.deliveryType = item
                self?.deiliveryTypeTF.text = "\(item) "
            }
            return false
        }
        return true
    }
}

//MARK: - API POST
extension DurationVC {
    private func postProductiApiCall() {
        let data =  AddProductSingleTon.shared
        let apiType = self.productBody == nil ? 1 : 2
        viewModelPostData.addProductApi(productId:self.productBody?.id ?? 0,apiType:apiType,name: data.name ?? "", productcategories: data.productcategories ?? "", brandName: data.brandName ?? "", taxcategory: data.taxcategory ?? "", mrp: data.mrp ?? "0", description: data.description ?? "", productguarantee: data.productguarantee ?? "", specificationvalue: data.specificationvalue ?? "", categoryspecification: data.categoryspecification ?? "", productoptions:  "", tag:  "", addproductoptions: data.addproductoptions ?? "", shipprofile: data.shipprofile ?? "", weightUnit: data.weightUnit ?? "", weight: data.weight ?? "", country: data.country ?? "", title: data.title ?? "", quantity: tfQuantity.text ?? "0", productcondition: productConditionTF.text ?? "", isavailablecod: data.isavailablecod ?? 0, deliverytype: data.deliverytype ?? 0, image: data.image ?? UIImage(),multipleImg: data.multiImages?.map({$0.image}) ?? [] , model: data.model ?? "", productType: data.productType ?? 0, provision: data.provision ?? "0", provisionRate: (data.provisionRate ?? "0"),subCategoryId: data.productSubCategoriesId ?? 0,categoryId: data.productCategoriesId ?? 0,deliverydays: data.deliveryDays ?? "",shippingtype: data.shippingType ?? "",shippingCountry: data.shippingCountries ?? "") { resp in
            self.callBack?()
            AddProductSingleTon.shared.newProductId = resp?.id ?? 0
            AddProductSingleTon.shared.durationComplete = true
        }
    }
}
