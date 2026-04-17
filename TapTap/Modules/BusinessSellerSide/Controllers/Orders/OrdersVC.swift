//
//  OrdersVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit
import DropDown

class OrdersVC: UIViewController, UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var ordersTableView: UITableView!
    @IBOutlet weak var dateFromTF: CustomTextField!
    @IBOutlet weak var dateToTF: CustomTextField!
    @IBOutlet weak var lblOrder: UILabel!
    @IBOutlet weak var BtnNavigationBar: UIButton!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - VARIABLES
    var arrayLbl = ["Pending"]
    private var isLoading = false
    let datePicker = UIDatePicker()
    let dropDown = DropDown()
    var selectedIndex = Int()
    private var viewModel = OrderListingViewModel()
    private var listData =  [OrderListingModelBody]()
    var parentVC = UIViewController()
    let datePicker2 = UIDatePicker()
    var dateFrom = Int()
    var dateTo = Int()
   
    var deliveryTime = Int()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
        listApiCall(showLoader: true, isloading: false)
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: UIButton) {
//        self.navigationController?.popViewController(animated: false)
        showSellerMenu()
    }
    @IBAction func btnSearchAction(_ sender: UIButton) {
        
        if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDatefrom.rawValue, comment: ""))
        } else if dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDateTo.rawValue, comment: ""))
        } else {
            self.listApiCall(showLoader: true, isloading: false)
        }
    }
    
    //MARK: - FUNCTIONS
    func setup(){
        if selectType == "seller" {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Seller", comment: ""), for: .normal)
           // self.lblOrder.isHidden  = false
        }  else {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Buyer", comment: ""), for: .normal)
           // self.lblOrder.isHidden = true
            //self.listApiCall()
        }
        dateToTF.delegate = self
        dateFromTF.delegate = self
        showDatePicker2()
        showDatePicker()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }

    // MARK: - DatePicker 2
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
        let endDate = datePicker2.date
       
        self.dateTo = Int(datePicker2.date.timeIntervalSince1970)
        dateToTF.text = formatter.string(from: endDate)
    }
    @objc func cancelDatePicker() {
        parentVC.view.endEditing(true)
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE , DATASOURCE
extension OrdersVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = ordersTableView.dequeueReusableCell(withIdentifier: "OrdersTVC") as! OrdersTVC
        
        if selectType == "seller" {
            
            cell.btnPending.isHidden = false
            cell.lblStatus.isHidden = true
        } else {
            cell.btnPending.isHidden = true
            cell.lblStatus.isHidden = false
        }
    
    
            
           cell.lblComplete.backgroundColor = .clear
           cell.completeView.backgroundColor = .clear
           
            
            //MARK: - set value
            if let orderNumber =  listData[indexPath.row].orderNo {
                cell.lblOrderNumber.text  = "\(NSLocalizedString("Order Number:", comment: "")) \(orderNumber)"
            }
            if let date = listData[indexPath.row].deliveryDate {
                cell.lblDate.text = date
            }
            if let customerName = listData[indexPath.row].customer?.name {
                cell.lblName.text = "Customer Name: \(customerName)"
            }
        
            if let price = listData[indexPath.row].total{
                cell.lblPrice.text = "$ \(price)"
            }
            if let status = listData[indexPath.row].orderStatus {
                if status == 1 {
                    cell.statuslbl.textColor = .green
                    cell.lblComplete.textColor = .green
                    cell.lblStatus.textColor = .green
                    cell.lblDeliveredBy.text = "Delivered By: \(getDateFromTimeStamp(timeInterval: Double(listData[indexPath.row].days ?? 0)))"
                    cell.btnPending.setTitle("  IN PROGRESS  ▼", for: .normal)
                    cell.lblComplete.text = "IN PROGRESS"
                        //NSLocalizedString("  ", comment: "")
                    cell.lblDeliveredBy.isHidden = false
                    cell.deliveryDaysVw.isHidden  = true
                }
                else if status == 0 {
                    cell.statuslbl.textColor = .orange
                    cell.lblComplete.textColor = .orange
                    cell.lblStatus.textColor = .orange
                    cell.btnPending.setTitle("  PENDING  ▼", for: .normal)
                    cell.lblComplete.text = "PENDING"
                    //NSLocalizedString("  PENDING", comment: "")
                    cell.lblDeliveredBy.isHidden =  true
                    cell.deliveryDaysVw.isHidden  = selectType == "seller" ? false : true
                } else if status == 2 {
                    cell.statuslbl.textColor  = AppColors.green.value
                    cell.lblComplete.textColor = AppColors.green.value
                    cell.lblStatus.textColor = AppColors.green.value
                    cell.lblComplete.text = "COMPLETED"
                    cell.btnPending.setTitle("  COMPLETED  ", for: .normal)
                    //NSLocalizedString("COMPLETED", comment: "")
                    cell.btnPending.isHidden = true
                    cell.lblDeliveredBy.isHidden = false
                    cell.lblDeliveredBy.text = "Delivered By: \(getDateFromTimeStamp(timeInterval: Double(listData[indexPath.row].days ?? 0)))"
                    cell.deliveryDaysVw.isHidden  = true
                }
            
        }
        cell.btnDeliveryDays.tag = indexPath.row
        cell.btnDeliveryDays.addTarget(self, action: #selector(btnDeliveryDays), for: .touchUpInside)
        cell.btnPending.tag = indexPath.row
        cell.btnPending.addTarget(self, action: #selector(btnpending), for: .touchUpInside)


        return cell
    }
    
    
    @objc func btnDeliveryDays(sender:UIButton) {
        let dropDown =  DropDown()
        
        dropDown.dataSource = ["2 days","3 days","5 days","7 days"]
        dropDown.anchorView = sender
        dropDown.bottomOffset = CGPoint(x: 0, y: (sender as AnyObject).frame.size.height)
        dropDown.show()
        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
            returnTimeStamp(days: Int(item.replacingOccurrences(of: " days", with: "")) ?? 0) { time in
                print(time)
                self?.deliveryTime = time
                let point = sender.convert(CGPoint.zero, to: self?.ordersTableView)
                if let indexPath = self?.ordersTableView.indexPathForRow(at: point) {
                    let cell = self?.ordersTableView.cellForRow(at: indexPath) as! OrdersTVC
                    cell.lblDeliveredBy.isHidden = false
                    cell.lblDeliveryDays.text = "    \(item)    ▼"

                }
            }
            }
    }
    
    @objc func btnpending(sender:UIButton) {

        print(self.listData[sender.tag])
        if let id = self.listData[sender.tag].id ,let orderStatus = self.listData[sender.tag].orderStatus{
        print(id)
        let dataSources = orderStatus == 0 ? ["In Progress"] :  orderStatus == 1 ? ["Completed"] : []
        dropDown.dataSource = dataSources
        dropDown.anchorView = sender
        dropDown.bottomOffset = CGPoint(x: 0, y: (sender as AnyObject).frame.size.height)
        dropDown.show()
        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
        
            self?.returnItemNo(item: dataSources,index: index,status: self?.listData[sender.tag].orderStatus ?? 0) { status in
                print(status)
                if self?.deliveryTime == 0 {
                    let date = Date()
                    self?.deliveryTime = Int(date.timeIntervalSince1970)
                }
                self?.viewModel.updateOrderStatusAPI(id: id, orderStatus: status, deliveryTime: self?.deliveryTime ?? Int(), onSuccess: {
                    self?.listApiCall(showLoader: true, isloading: false)
                })
            }
            }
        }
    }

    
    
    
    
    func returnItemNo(item:[String],index : Int,status: Int,onSuccess:@escaping((Int)->())) {
        switch item[index] {
        case "Pending" : onSuccess(0)
        case "In Progress" : onSuccess(1)
        case "Completed" : onSuccess(2)
        default: print(item)
        }

    }
    

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let orderID = listData[indexPath.row].id {
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "ProductListPersonalVC") as! ProductListPersonalVC
            vc.orderId = orderID
            self.navigationController?.pushViewController(vc, animated: false)
        }
    }
}

//MARK: - API'S
extension OrdersVC {
    private func listApiCall(showLoader:Bool,isloading:Bool){
        self.listData.removeAll()
        self.ordersTableView.delegate  = self
        self.ordersTableView.dataSource = self
        viewModel.orderListingApi(dateFrom: dateFrom, dateTo: dateTo,showLoader: showLoader,pageNumber: viewModel.orderCurrentPage,totalItemPerPage: 15,isLoading: isloading) { data in
            
            if let data = data {
                if isloading == false {
                    self.listData = data
                }else {
                    self.listData.append(contentsOf: data)
                }
            }
            
            
            if self.listData.count == 0 {
                self.ordersTableView.setNoDataMessage("No order found", txtColor: .white)
            }
            
            self.isLoading = true
            self.ordersTableView.reloadData()
            self.isLoading = false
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
extension OrdersVC: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let collViewHeight = scrollView.frame.size.height
        if ordersTableView.isDragging {
            if offsetY + collViewHeight > contentHeight {
                if !isLoading && self.viewModel.orderCurrentPage <= self.viewModel.orderTotalPages {
                    self.isLoading = true // Set isLoading to true before making the API call
                    self.viewModel.orderCurrentPage += 1
                    self.listApiCall(showLoader: false, isloading: true)
                }
            }
        }
    }
}
