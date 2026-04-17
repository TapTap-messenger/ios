//
//  AddSellerUserVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit
import CountryPickerView

class AddSellerUserVC: UIViewController ,UITextFieldDelegate{
    
    //MARK:  - OUTLETS
    @IBOutlet weak var fullNameTF: CustomTextField!  
    @IBOutlet weak var countryFlagImage: UIImageView!
    @IBOutlet weak var userNameTF: CustomTextField!
    @IBOutlet weak var userEmailTF: CustomTextField!
    @IBOutlet weak var countryTF: CustomTextField!
    @IBOutlet weak var passwordTF: CustomTextField!
    @IBOutlet weak var confirmPasswordTF: CustomTextField!
    @IBOutlet weak var phoneNumberTF: CustomTextField!
    @IBOutlet weak var stateTF: CustomTextField!
    @IBOutlet weak var lblCountryCode: UILabel!
    @IBOutlet weak var sideMenuBtn : UIButton!
    
    //MARK: - Variables
    let countryPickerView = CountryPickerView()
    private var viewModel = AuthViewModel()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        countryPickerView.delegate = self
        phoneNumberTF.delegate = self
        countryTF.delegate = self
        setDarkModelayout()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    //MARK: - ACTION
    @IBAction func btnPhoneNumberPicker(_ sender: UIButton) {
        countryPickerView.showCountriesList(from: self)
    }
    @IBAction func btnSaveAndContnue(_ sender: UIButton) {
        postUserApiCall()
    }
    @IBAction func btnCountryPicker(_ sender: UIButton) {
        countryPickerView.showCountriesList(from: self)
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {
        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
    }
    
    //MARK: - FUNCTION
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == phoneNumberTF {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        return true
    }
}

//MARK: - Extensions CountryPickerViewDelegate
extension AddSellerUserVC: CountryPickerViewDelegate {
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        self.lblCountryCode.text = country.phoneCode
        self.countryFlagImage.image = country.flag
        self.countryTF.text = country.name
    }
}

//MARK: - API 's
extension AddSellerUserVC {
    private func postUserApiCall(){
        viewModel.addUserBySellerApi(username: fullNameTF.text ?? "", name: userNameTF.text ?? "" , email: userEmailTF.text ?? "", password: passwordTF.text ?? "", phone: phoneNumberTF.text ?? "0" , countryCode: 12, country: countryTF.text ?? "", state: "Himachal pardesh") {
            self.navigationController?.popViewController(animated: false)
        }
    }
    
    //MARK: - DARK MODE 
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
              sideMenuBtn.tintColor = .white
          } else {
              sideMenuBtn.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              sideMenuBtn.tintColor = .white
          } else {
              sideMenuBtn.tintColor = .black
          }
      }

}
