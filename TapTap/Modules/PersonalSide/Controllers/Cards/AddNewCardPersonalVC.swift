//
//  AddNewCardPersonalVC.swift
//  TapTap
//
//  Created by cql199 on 22/08/22.
//

import UIKit

class AddNewCardPersonalVC: UIViewController ,UITextFieldDelegate{
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfName: UITextField!
    @IBOutlet weak var tfExpireDate: UITextField!
    @IBOutlet weak var tfCardNumber: UITextField!
    @IBOutlet weak var tfCVCcode: UITextField!
    @IBOutlet weak var btnBack : UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = AtmCardViewModel()
    let datePicker = UIDatePicker()
    let Months = ["January","Febrary","March","April","May","June","July","August","September","October","November","December"]
    var arrMonthCode = ["01","02","03","04","05","06","07","08","09","10","11","12"]
    var monthPickerView = UIPickerView()
    var arrYear = [Int]()
    var month = ""
    var year = ""
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setDarkModelayout()
        setUp()
        tfCVCcode.delegate = self
    }
    
    func setUp()
    {
        tfCardNumber.delegate = self
        tfCVCcode.delegate = self
        tfExpireDate.delegate = self
        tfCVCcode.keyboardType = .numberPad
        tfCVCcode.isSecureTextEntry = true
        let cal = Calendar.current
        var date = cal.startOfDay(for: Date())
        for _ in 1 ... 12 {
            let day = cal.component(.year, from: date)
            arrYear.append(day)
            date = cal.date(byAdding: .year, value: 1, to: date)!
        }
        print("arrYear--\(arrYear)")
        monthPickerView.delegate = self
        tfExpireDate.inputView = monthPickerView
    }
    
    
    //MARK: - ACTION
    @IBAction func btnSaveAction(_ sender: UIButton) {
        addCardApiCall()
    }
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
//    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
//          switch textField{
//          case  tfCVCcode:
//              return range.location < 3
//          case tfName :
//              return range.location < 25
//          case tfCardNumber :
//              return range.location < 18
//          default:
//              return true
//          }
//      }
    
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        guard let text = textField.text else {
            return true
        }
      
        
        let lastText = (text as NSString).replacingCharacters(in: range, with: string) as String
        
        if tfCardNumber == textField {
            textField.text = lastText.format("nnnn nnnn nnnn nnnn", oldString: text)
            return false
        } else if tfExpireDate == textField {
            textField.text = lastText.format("nn-nnnn", oldString: text)
            return false
        }else if tfCVCcode == textField {
            textField.text = lastText.format("nnn", oldString: text)
            return false
        }
        
        
        
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        if textField == self.tfCardNumber{
            if !self.tfCardNumber.text!.isEmpty && self.tfCardNumber.text!.count > 16{
            }
        }else if textField == self.tfExpireDate{
            if !self.tfExpireDate.text!.isEmpty && self.tfExpireDate.text!.count > 4{
                self.tfExpireDate.text = "\(self.tfExpireDate.text!)"
            }
        }
        return true
    }
    
    
}

//MARK: - API'S
extension AddNewCardPersonalVC {
    private func addCardApiCall(){
        if tfName.text?.trimmingCharacters(in: .whitespaces).isEmpty == true{
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter name", comment: ""))
        }else if tfCardNumber.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter card number", comment: ""))
        }else if tfCardNumber.text?.count ?? 0 < 16 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter valid card number", comment: ""))
        }else if tfExpireDate.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter expiry date", comment: ""))
        }else if tfCVCcode.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter cvv", comment: ""))
        } else {
            viewModel.addNewCardApi(cardType: "2", name: tfName.text ?? "", cardNumber: tfCardNumber.text ?? "", Expiry: tfExpireDate.text ?? "") {
                self.navigationController?.popViewController(animated: true)
            }
        }
        
        
    }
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
extension AddNewCardPersonalVC:UIPickerViewDelegate,UIPickerViewDataSource
{
    //MARK: Uipikcerview
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if component == 0
        {
            return Months.count
        }
        return arrYear.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if component == 0
        {
            return Months[row].description
        }
        return arrYear[row].description
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int)
    {
        if component == 0
        {
            if year == ""
            {
                year = arrYear[0].description
            }
            month = arrMonthCode[row].description
        }
        else
        {
            if month == ""
            {
                month = arrMonthCode[0].description
            }
            year = arrYear[row].description
        }
        tfExpireDate.text = "\(month)-\(year)"
    }
    
    
}
