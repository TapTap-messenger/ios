//
//  ReturnRequestVC.swift
//  TapTap
//
//  Created by cql199 on 16/08/22.
//

import UIKit

class ReturnRequestVC: UIViewController, UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var dateFromTF: UITextField!
    @IBOutlet weak var dateToTF: UITextField!
    @IBOutlet weak var returnRequestTV: UITableView!
    @IBOutlet weak var BtnNavigationBar: UIButton!
    @IBOutlet weak var btnSideMenu : UIButton!
    
    //MARK: - VARIABLE
    let datePicker = UIDatePicker()
    let datePicker2 = UIDatePicker()
    var lconut = 0
    lazy var viewModel = OrderListingViewModel()
    var listBody : [OrderListingModelBody]?
    var dateFrom = Int()
    var dateTo = Int()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
        setUpData(dateFrom: 0, dateTo: 0)
    }
    
    //MARK: - ACTION
    @IBAction func sideMenuBtn(_ sender: UIButton) {

        showSellerMenu()
    }
    
    
    @IBAction func SearchBtn(_ sender: UIButton) {
        if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDatefrom.rawValue, comment: ""))
        }else if dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDateTo.rawValue, comment: ""))
        }else {
            setUpData(dateFrom: self.dateFrom, dateTo: self.dateTo)
        }
    }
    
    //MARK: - FUNCTIONS
    func setup(){
        if selectType == "seller" {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Seller", comment: ""), for: .normal)
        }  else {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Buyer", comment: ""), for: .normal)
        }
        returnRequestTV.delegate  = self
        returnRequestTV.dataSource = self
        dateToTF.delegate = self
        dateFromTF.delegate = self
        showDatePicker()
        showDatePicker2()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    func setUpData(dateFrom: Int,dateTo:Int){
        //GAURAV
        viewModel.orderReturnListingApi(dateFrom: dateFrom, dateTo: dateTo,pageNumber: 1,totalItemPerPage: 50) { resp in
            self.listBody = resp
            if resp?.count == 0 {
                self.returnRequestTV.setNoDataMessage("No return order", txtColor: .white)
            }else {
                self.returnRequestTV.backgroundView = nil
            }
            self.returnRequestTV.reloadData()
        }
    }
    
    
    func showDatePicker() {
        //        datePicker2.maximumDate = Date()
        datePicker.datePickerMode = .date
        
        if #available(iOS 14.0, *) {
            datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelDatePicker))
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(donedatePicker2))
        
        toolbar.setItems([doneButton, spaceButton, cancelButton], animated: false)
        dateFromTF.inputAccessoryView = toolbar
        dateFromTF.inputView = datePicker
    }
    @objc func donedatePicker2() {
        self.view.endEditing(true)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let endDate = datePicker.date
      
        self.dateFrom = Int(datePicker.date.timeIntervalSince1970)
        dateFromTF.text = formatter.string(from: endDate)
    }
    
    
    // MARK: - DatePicker 2
    func showDatePicker2() {

        //        datePicker2.maximumDate = Date()
        datePicker2.datePickerMode = .date
        
        if #available(iOS 14.0, *) {
            datePicker2.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelDatePicker))
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(donedatePicker))
        
        toolbar.setItems([doneButton, spaceButton, cancelButton], animated: false)
        dateToTF.inputAccessoryView = toolbar
        dateToTF.inputView = datePicker
    }
    @objc func donedatePicker() {
        self.view.endEditing(true)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let endDate = datePicker.date
       
        self.dateTo = Int(datePicker.date.timeIntervalSince1970)
        dateToTF.text = formatter.string(from: endDate)
    }
    @objc func cancelDatePicker() {
        self.view.endEditing(true)
    }
}

//MARK:  - EXTENSION TABLEVIEW DELEGATE , DATASOURCE
extension  ReturnRequestVC : UITableViewDelegate,UITableViewDataSource {
   
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            
        return listBody?.count ?? 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = returnRequestTV.dequeueReusableCell(withIdentifier: "ReturnRequestTVC") as! ReturnRequestTVC
        cell.listing = listBody?[indexPath.row]
        cell.btnAccept.tag = indexPath.row
        cell.btnReject.tag = indexPath.row
        cell.btnAccept.addTarget(self, action: #selector(btnAcceptReq(_:)), for: .touchUpInside)
        cell.btnReject.addTarget(self, action: #selector(btnRejectReq(_:)), for: .touchUpInside)
        return cell
    }
    
    @objc func btnAcceptReq(_ sender: UIButton){
        if let reqId = listBody?[sender.tag].id {
            viewModel.accRejReturnAPI(id: reqId, returnStatus: 1) {
                self.listBody?[sender.tag].status = 1
                self.returnRequestTV.reloadData()
            }
        }
        
    }
    @objc func btnRejectReq(_ sender: UIButton){
        if let reqId = listBody?[sender.tag].id {
            viewModel.accRejReturnAPI(id: reqId, returnStatus: 2) {
                self.listBody?[sender.tag].status = 2
                self.returnRequestTV.reloadData()
            }
        }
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
