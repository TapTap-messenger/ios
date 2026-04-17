//
//  MyAccountProfileVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class MyAccountProfileVC: UIViewController , UITextFieldDelegate{
    
    //MARK: - OUTLES
    @IBOutlet weak var profileImg: UIImage!
    @IBOutlet weak var txtDatePicker: UITextField!
    @IBOutlet weak var tfUserName: CustomTextField!
    @IBOutlet weak var tfEmail: CustomTextField!
    @IBOutlet weak var tfDateOfBirth: CustomTextField!
    @IBOutlet weak var tfPhoneNumber: CustomTextField!
    @IBOutlet weak var tfFullName: CustomTextField!
    @IBOutlet weak var tfCountry: CustomTextField!
    @IBOutlet weak var tfBankAcountNumber: CustomTextField!
    @IBOutlet weak var tfAccountHolderName: CustomTextField!
    @IBOutlet weak var tfSwiftCode: CustomTextField!
    @IBOutlet weak var tfBankAdress: CustomTextField!
    @IBOutlet weak var btnSideMenu : UIButton!
    
    //MARK: - VARIABLE
    let datePicker = UIDatePicker()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnSaveAction(_ sender: UIButton) {
        
    }
    @IBAction func btnSideMenu(_ sender: Any) {
        //        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
    @IBAction func btnSeeTotalAccount(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "SeeTotalAccountVC") as! SeeTotalAccountVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    //MARK: - FUNCTION
    func setup() {
        showDatePicker()
        txtDatePicker.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    func showDatePicker(){
        //Formate Date
        datePicker.datePickerMode = .date
        //ToolBar
        let toolbar = UIToolbar();
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(donedatePicker));
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelDatePicker));
        
        toolbar.setItems([doneButton,spaceButton,cancelButton], animated: false)
        
        txtDatePicker.inputAccessoryView = toolbar
        txtDatePicker.inputView = datePicker
    }
    
    @objc func donedatePicker(){
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        txtDatePicker.text = formatter.string(from: datePicker.date)
        self.view.endEditing(true)
    }
    
    @objc func cancelDatePicker(){
        self.view.endEditing(true)
    }
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
        } else {
            btnSideMenu.tintColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
        } else {
            btnSideMenu.tintColor = .black
        }
    }
}
