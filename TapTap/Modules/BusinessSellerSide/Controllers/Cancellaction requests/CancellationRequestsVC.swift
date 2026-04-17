//
//  CancellationRequestsVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class CancellationRequestsVC: UIViewController,UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var dateFromTF: UITextField!
    @IBOutlet weak var dateToTF: UITextField!
    @IBOutlet weak var cancellationTableview: UITableView!
    @IBOutlet weak var BtnNavigationBar: UIButton!
    @IBOutlet weak var btnSideMenu : UIButton!
    
    //MARK: - VARIABLE
    let datePicker = UIDatePicker()
    private var viewModel = OrderCancelViewModel()
    private var listData = [OrderCancellationRequestModelBody]()
    var parentVC = UIViewController()
    let datePicker2 = UIDatePicker()
    var dateFrom = Int()
    var dateTo = Int()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        listApiCall(dateFrom: 0, dateTo: 0)
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func sideMenuBtn(_ sender: Any) {
        //NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let vcToShow = storyBoard.instantiateViewController(withIdentifier: "SideMenuTableVC") as! SideMenuTableVC
//        self.view.addSubview(vcToShow.view)
//        self.addChild(vcToShow)
        showSellerMenu()
    }
    
    
    @IBAction func searchBtn(_ sender: Any) {
        if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDatefrom.rawValue, comment: ""))
        }else if dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDateTo.rawValue, comment: ""))
        }else {
            listApiCall(dateFrom: self.dateFrom, dateTo: self.dateTo)
        }
    }
    
    //MARK: - FUNCTIONS
    func setup(){
        if selectType == "seller" {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Seller", comment: ""), for: .normal)
        }  else {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Buyer", comment: ""), for: .normal)
        }
        cancellationTableview.delegate  = self
        cancellationTableview.dataSource = self
        dateToTF.delegate = self
        dateFromTF.delegate = self
        showDatePicker()
        showDatePicker2()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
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
extension  CancellationRequestsVC : UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = cancellationTableview.dequeueReusableCell(withIdentifier: "CancellationRequestsTVC") as! CancellationRequestsTVC
        
        //set data
        if let orderID  = listData[indexPath.row].orderno {
            cell.lblOderNumber.text = NSLocalizedString("Order Number", comment: "") + String(orderID)
        }
        if let reason = listData[indexPath.row].reason {
            cell.lblReason.text = reason
        }
        if let name = listData[indexPath.row].customer?.username {
            cell.lblInvoiceName.text = name
        }
        if let invoiceNumber = listData[indexPath.row].orderno {
            cell.INVOICEnuMBER.text = invoiceNumber
        }
        
        if let date = listData[indexPath.row].created{
            cell.lblDate.text = "\(getDateFromTimeStamp(timeInterval: Double(date)))"
        }
        
        return cell
    }
}
 
//MARK: - API'S
extension CancellationRequestsVC {
    private func listApiCall(dateFrom: Int, dateTo: Int){
//        viewModel.orderCancelListApi(dateFrom: dateFrom, dateTo: dateTo) { data in
//            self.listData = data ?? [OrderCancellationRequestModelBody]()
//            if self.listData.count == 0 {
//                self.cancellationTableview.setNoDataMessage("No cancel order", txtColor: .white)
//            }
//            self.cancellationTableview.reloadData()
//        }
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
