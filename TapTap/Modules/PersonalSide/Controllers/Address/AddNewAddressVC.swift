//
//  AddNewAddressVC.swift
//  TapTap
//
//  Created by cql136 on 23/08/22.
//

import UIKit

class AddNewAddressVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfCountry: UITextField!
    @IBOutlet weak var tfZipCode: UITextField!
    @IBOutlet weak var tfCity: UITextField!
    @IBOutlet weak var tfState: UITextField!
    @IBOutlet weak var tfAddress: UITextField!
    @IBOutlet weak var tfPhoneNuber: UITextField!
    @IBOutlet weak var lblLastName: UITextField!
    @IBOutlet weak var lblFirstName: UITextField!
    @IBOutlet weak var btnBack: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = AddAddressViewMidel()
    var firstName : String?
    var lastName = String()
    var phoneNumber = String()
    var address = String()
    var state = String()
    var city = String()
    var zipCode = String()
    var country = String()
    var isEdit = false
    var id = Int()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
        //MARK: - FUNCTION
    private func setup(){
        if isEdit{
            lblFirstName.text = firstName
            lblLastName.text = lastName
            tfPhoneNuber.text = phoneNumber
            tfAddress.text = address
            tfState.text = state
            tfCity.text = city
            tfZipCode.text = zipCode
            tfCountry.text = country
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnback(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func btnSaveAction(_ sender: UIButton) {
        if isEdit {
            updateAddress()
        }
        else {
            addAddressApiCall()
        }
    }
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            btnBack.tintColor = .white
          } else {
              btnBack.tintColor = .black
          }
      }
      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              btnBack.tintColor = .white
          } else {
              btnBack.tintColor = .black
          }
      }
}

//MARK: - API'S
extension AddNewAddressVC {
    private func addAddressApiCall(){
        viewModel.addAddressApi(firstname: lblFirstName.text ?? "", lastname: lblLastName.text ?? "", address: tfAddress.text ?? "", state: tfState.text ?? "" , city: tfCity.text ?? "", country: tfCountry.text ?? "", postalcode: tfZipCode.text ?? "", phone: tfPhoneNuber.text ?? "", id: Store.userDetails?.id ?? 0) {
            let alert = UIAlertController(title: "Add address", message: "Successfully added ", preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
                self.navigationController?.popViewController(animated: true)
            })
            alert.addAction(ok)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
    }
    
    private func updateAddress(){
        viewModel.updateAddressApi(firstname:  lblFirstName.text ?? "", lastname: lblLastName.text ?? "", address: tfAddress.text ?? "", state: tfState.text ?? "", city: tfCity.text ?? "", country: tfCountry.text ?? "", postalcode: tfZipCode.text ?? "", phone: tfPhoneNuber.text ?? "", id: self.id) {
            let alert = UIAlertController(title: "Add address", message: "Successfully edited ", preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
                self.navigationController?.popViewController(animated: true)
            })
            alert.addAction(ok)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
    }
}
