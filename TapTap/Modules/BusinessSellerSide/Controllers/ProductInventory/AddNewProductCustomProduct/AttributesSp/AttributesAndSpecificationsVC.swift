//
//  AttributesAndSpecificationsVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit

class AttributesAndSpecificationsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfSpecificationValue: CustomTextField!
    @IBOutlet weak var tfModel: CustomTextField!
    @IBOutlet weak var tfProductG: CustomTextField!
    @IBOutlet weak var tfCatgorySpecifications: UITextField!
    
    //MARK: - VAIRABLES
    var productBody : GetProductListingModelBody?
    var callBack : (()->())?
   //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }

    //MARK: - FUCNTION
    private func setup(){
        setPreFilledData()
    }
    
    //MARK: - ACTIONS
    @IBAction func btnNextAction(_ sender: UIButton) {
        if validateAttributesAndSpecifications(){
            putData()
        }
        
    }
}

extension AttributesAndSpecificationsVC {
    
    func validateAttributesAndSpecifications() -> Bool{
        if tfProductG.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidProductGDay.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    func setPreFilledData(){
        
        if let body = productBody {
            AddProductSingleTon.shared.attributeComplete = true
            tfSpecificationValue.text = body.specificationvalue ?? ""
            tfProductG.text = body.productguarantee ?? ""
            tfCatgorySpecifications.text = body.specificationvalue ?? ""
            tfModel.text = body.model ?? ""
            AddProductSingleTon.shared.specificationvalue = tfSpecificationValue.text
            AddProductSingleTon.shared.model = tfModel.text
            AddProductSingleTon.shared.productguarantee = tfProductG.text
            AddProductSingleTon.shared.categoryspecification = tfCatgorySpecifications.text
            
        } else {
            tfModel.text = AddProductSingleTon.shared.model
            tfSpecificationValue.text = AddProductSingleTon.shared.specificationvalue
            tfProductG.text = AddProductSingleTon.shared.productguarantee
            tfCatgorySpecifications.text = AddProductSingleTon.shared.categoryspecification
        }
        
         
    }
    
    func putData() {
        AddProductSingleTon.shared.attributeComplete = true
        AddProductSingleTon.shared.specificationvalue = tfSpecificationValue.text
        AddProductSingleTon.shared.model = tfModel.text
        AddProductSingleTon.shared.productguarantee = tfProductG.text
        AddProductSingleTon.shared.categoryspecification = tfCatgorySpecifications.text
        self.callBack?()
    }
}
