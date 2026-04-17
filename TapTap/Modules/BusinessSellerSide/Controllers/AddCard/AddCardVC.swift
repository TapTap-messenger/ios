//
//  AddCardVC.swift
//  Buddies
//
//  Created by cqlapple on 18/03/1944 Saka.
//

import UIKit
import DropDown

class AddCardVC: UIViewController, UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var mthTF: UITextField!
    @IBOutlet weak var yearTF: UITextField!
    @IBOutlet weak var headerBackView: UIView!
    @IBOutlet weak var cvvTF: CustomTextField!
    @IBOutlet weak var headerLbl: UILabel!
    @IBOutlet weak var btnAdd: UIButton!
    @IBOutlet weak var nameOfCardTF: UITextField!
    @IBOutlet weak var cardNumberTF: UITextField!
    
    //MARK: - VARIABLES
    //    let dropDown = DropDown()
    var imFrom = -1
    let datePicker = UIDatePicker()
    private var viewModel = AtmCardViewModel()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - ACTION
    @IBAction func btnPop(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func addCardVCbtn(_ sender: UIButton) {
        AddCardApiCall(cardType: "0", name: nameOfCardTF.text ?? "", cardNumber: cardNumberTF.text ?? "", month:  mthTF.text ?? "", year: yearTF.text ?? "" )
    }
    @IBAction func monthBtn(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(identifier: "DatePickerVC") as! DatePickerVC
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] data in
            self?.mthTF.text = data.convertToFormat("MM")
            let dateFormatter = DateFormatter()
            //dateFormatter.dateFormat =  "yyyy-MM-dd hh:MM:ss +SSSS"
            dateFormatter.dateFormat = "MM"
        }
        self.present(vc, animated: false, completion: nil)
    }
    
    @IBAction func btnYear(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(identifier: "DatePickerVC") as! DatePickerVC
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] data in
            self?.yearTF.text = data.convertToFormat("yyyy")
            let dateFormatter = DateFormatter()
          //  "yyyy-MM-dd hh:MM:ss +SSSS"
            dateFormatter.dateFormat = "yyyy"
        }
        self.present(vc, animated: false, completion: nil)
    }
    
    //MARK: - Function
    func setup(){
        mthTF.delegate = self
        yearTF.delegate = self
        cvvTF.delegate = self
        cardNumberTF.delegate  = self
        headerBackView.layer.cornerRadius = 10
        headerBackView.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        let datePickerView = UIDatePicker()
        datePickerView.datePickerMode = .date
        if #available(iOS 13.4, *) {
            datePickerView.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        yearTF.inputView = datePickerView
        mthTF.inputView = datePickerView
        datePickerView.addTarget(self, action: #selector(handleDatePicker(sender:)), for: .valueChanged)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == cvvTF {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        else if textField == cardNumberTF {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
        else if textField == mthTF {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        } else if textField == yearTF {
            let allow = CharacterSet.decimalDigits
            let char  = CharacterSet(charactersIn: string)
            return allow.isSuperset(of: char)
        }
//        switch textField{
//        case  tfCVCcode:
//            return range.location < 3
//        case tfName :
//            return range.location < 25
//        case tfCardNumber :
//            return range.location < 18
//        default:
//            return true
//        }
        return true
    }
    
    //DATE PICKER
    @objc func handleDatePicker(sender: UIDatePicker) {
        _ = DateFormatter()
    }
}

//MARK: - API'S
extension AddCardVC {
    private func AddCardApiCall(cardType:String,name:String,cardNumber:String,month:String,year:String){
        viewModel.addCardApi(cardType: cardType, name: name, cardNumber: cardNumber, month: month, year: year) {
            let alert = UIAlertController(title: "Card add", message: "add card successful", preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
                self.navigationController?.popViewController(animated: true)
            })
            alert.addAction(ok)
            let cancel = UIAlertAction(title: "Cancel", style: .default, handler: { action in self.dismiss(animated: true, completion: nil)
            })
            alert.addAction(cancel)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
    }
 
}



