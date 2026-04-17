//
//  ShippingVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit

class ShippingVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfCountry: CustomTextField!
    @IBOutlet weak var tfWeight: UITextField!
    
    //MARK: - VARIABELS
    var productBody : GetProductListingModelBody?
    var callBack : (()->())?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        tfWeight.keyboardType = .numberPad
        setup()
    }

    //MARK: - ACTION
    @IBAction func btnNextAction(_ sender: UIButton) {
        if validateShipping(){
            putData()
        }
       
    }
    //MARK: - FUCNTION
    private func setup(){
        setPreFilledData()
    }
}

//MARK: - API's
extension ShippingVC {
    
    func validateShipping() ->  Bool{
        if tfWeight.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidWeight.rawValue, comment: ""))
            return false
        }
        
        if tfCountry.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCountry.rawValue, comment: ""))
            return false
        }
        
        return true
    }
    
    func setPreFilledData(){
        if let body = productBody {
            AddProductSingleTon.shared.shipComplete = true
            tfCountry.text =  body.country ?? ""
            tfWeight.text = body.weight ?? ""
            AddProductSingleTon.shared.country = tfCountry.text
            AddProductSingleTon.shared.weight = tfWeight.text
        }else {
            tfCountry.text =  AddProductSingleTon.shared.country
             tfWeight.text = AddProductSingleTon.shared.weight
        }
         
    }
    
    private func putData(){
        AddProductSingleTon.shared.shipComplete = true
        AddProductSingleTon.shared.country = tfCountry.text
        AddProductSingleTon.shared.weight = tfWeight.text
        self.callBack?()
    }
}
