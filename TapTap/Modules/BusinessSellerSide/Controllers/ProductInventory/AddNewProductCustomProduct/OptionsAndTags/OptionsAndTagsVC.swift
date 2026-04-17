//
//  OptionsAndTagsVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit
import DropDown

class OptionsAndTagsVC: UIViewController ,UITextFieldDelegate{
    
    @IBOutlet weak var tfAddProduct: CustomTextField!
    @IBOutlet weak var tfProductTags: CustomTextField!
    
    var callBack : (()->())?
    var productId = Int()
    var productBody : GetProductListingModelBody?
    lazy var viewModelPostData = ProductDetailsOrListViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        tfAddProduct.delegate = self
       // setPreFilledData()
    }
    
    func setPreFilledData(){
        tfProductTags.text = AddProductSingleTon.shared.tag
        tfAddProduct.text = AddProductSingleTon.shared.productoptions
    }
    
    @IBAction func btnNext(_ sender: Any) {
        
        if validateOptionsAndTags() {
            let option = tfAddProduct.text == "No" ? 0 : 1
            if  let productId = option == 0 ? AddProductSingleTon.shared.newProductId : productId {
                viewModelPostData.addProductTags(productId: productId, tag: tfProductTags.text ?? "", addproductoptions: option) {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
        
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == tfAddProduct {
            let dropDown = DropDown()
            dropDown.dataSource = ["Yes","No"]
            dropDown.anchorView = tfAddProduct
            dropDown.width = tfAddProduct.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (tfAddProduct as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                
                if index == 0 {
                    let vc = self?.storyboard?.instantiateViewController(withIdentifier: "AddOptionsVC") as! AddOptionsVC
                    vc.callBack = { [weak self] resp in
                        self?.tfAddProduct.text = "Yes"
                        self?.productId = resp
                    }
                    self?.navigationController?.pushViewController(vc, animated: false)
                }else {
                    self?.tfAddProduct.text = "No"
                }
            }
            return false
        }
        return true
    }
    
    
    func validateOptionsAndTags() -> Bool{
        if tfProductTags.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductTags.rawValue, comment: ""))
            return false
        }
        
        if tfAddProduct.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductOptions.rawValue, comment: ""))
            return false
        }
        
        return true
    }
    
    
}


