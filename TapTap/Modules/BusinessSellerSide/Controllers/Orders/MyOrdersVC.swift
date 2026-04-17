//
//  MyOrdersVC.swift
//  TapTap
//
//  Created by cql213 on 11/04/24.
//

import UIKit
import DropDown

enum OrderScreens {
    case current
    case canceled
    case returns
}

class MyOrdersVC: UIViewController, UITextFieldDelegate {

    
    //MARK: - OUTLETS
    @IBOutlet weak var tfSearchByName: CustomTextField!
    @IBOutlet weak var documentButton: UIButton!
    @IBOutlet weak var searchButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titlelabel: UILabel!
    @IBOutlet var searchBgView: [CustomView]!
    @IBOutlet weak var ordersTableView: UITableView!
    @IBOutlet weak var dateFromTF: CustomTextField!
    @IBOutlet weak var dateToTF: CustomTextField!
    @IBOutlet weak var lblOrder: UILabel!
    @IBOutlet weak var BtnNavigationBar: UIButton!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - VARIABLES
    var arrayLbl = ["Pending"]
    let datePicker = UIDatePicker()
    let dropDown = DropDown()
    var selectedIndex = Int()
    private var viewModel = OrderListingViewModel()
    private var canceledOrderViewModel = OrderCancelViewModel()
    private var listData =  [OrderListingModelBody]()
    private var searchedData =  [OrderListingModelBody]()
    var parentVC = UIViewController()
    let datePicker2 = UIDatePicker()
    var dateFrom = Int()
    var dateTo = Int()
    var ordersType: OrderScreens = .current
    var deliveryTime = Int()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        tfSearchByName.clearButtonMode = .whileEditing
        setup()
        setDarkModelayout()
        listApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func didTapSearch(_ sender: UIButton) {
        backButton.isHidden = false
        tranlateText(text: "Search Order", label: titlelabel)
        documentButton.isHidden = true
        searchButton.isHidden = true
        tfSearchByName.text = ""
        dateToTF.text = ""
        dateFromTF.text = ""
        sender.isSelected = !sender.isSelected
        for i in searchBgView {
            i.isHidden = false
        }
        self.listData.removeAll()
        setNoDataMsg(text: "Search By Product\n Name",txtColor: "btnBgColor",imageName: "SearchData")
        self.ordersTableView.reloadData()
    }
    
    @IBAction func didTapBackButton(_ sender: Any) {
        self.view.endEditing(true)
        setTitles()
        backButton.isHidden = true
        documentButton.isHidden = false
        searchButton.isHidden = false
        tfSearchByName.text = ""
        dateFromTF.text = ""
        dateToTF.text = ""
        dateFrom = 0
        dateTo = 0
        for i in searchBgView {
            i.isHidden = true
        }
        self.listApiCall()
    }
    
    @IBAction func btnSideMenu(_ sender: UIButton) {
//        self.navigationController?.popViewController(animated: false)
        showSellerMenu()
    }
    
    @IBAction func btnSearchAction(_ sender: UIButton) {

        if tfSearchByName.text?.trimmingCharacters(in: .whitespaces).isEmpty == false && dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true && dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {

            listData = searchedData.map { order in
                var filteredOrder = order
                if let orderItems = order.orderItems {
                    let filteredItems = orderItems.filter { item in
                        if let productName = item.productName {
                            return productName.range(of: tfSearchByName.text ?? "", options: .caseInsensitive) != nil
                        }
                        return false
                    }
                    filteredOrder.orderItems = filteredItems.isEmpty ? nil : filteredItems
                }
                return filteredOrder
            }.filter { order in
                return order.orderItems != nil
            }

            
            
            if self.listData.count == 0 {
                setNoDataMsg(text: self.backButton.isHidden == false ? "No Order\n Found" : "There are no orders yet",txtColor: "btnBgColor",imageName: self.backButton.isHidden == false ? "No Search data" : "image 37")
            } else {
                self.ordersTableView.backgroundView = nil
            }
            self.ordersTableView.reloadData()
        } else if tfSearchByName.text?.trimmingCharacters(in: .whitespaces).isEmpty == false && dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == false && dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == false {
            self.listApiCall(isFromSearch: true,searchText: tfSearchByName.text?.trimmingCharacters(in: .whitespaces) ?? "")
        } else if tfSearchByName.text?.trimmingCharacters(in: .whitespaces).isEmpty == true && dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == false && dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == false{
            self.listApiCall(isFromSearch: true)
        } else {
            if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty != true || dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty != true {
                if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDatefrom.rawValue, comment: ""))
                } else if dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDateTo.rawValue, comment: ""))
                } else {
                    self.listApiCall(isFromSearch: true)
                }
            }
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
        btnSideMenu.sd_setImage(with: URL(string: (Store.userDetails?.image ?? "")), for: .normal)
        dateToTF.delegate = self
        dateFromTF.delegate = self
        showDatePicker2()
        showDatePicker()
        btnSideMenu.layer.cornerRadius = 22
        btnSideMenu.clipsToBounds = true
        setTitles()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    func setTitles() {
        switch ordersType {
        case .current:
            tranlateText(text: "Orders", label: titlelabel)
        case .canceled:
            tranlateText(text: "Canceled", label: titlelabel)
        case .returns:
            tranlateText(text: "Returns", label: titlelabel)
        }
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
        view.endEditing(true)
    }

}
//MARK: - API'S
extension MyOrdersVC {
    private func listApiCall(isFromSearch: Bool = false, searchText: String = ""){
        self.listData.removeAll()
        self.searchedData.removeAll()
        self.ordersTableView.delegate  = self
        self.ordersTableView.dataSource = self
        
        switch ordersType {
        case .current:
            viewModel.orderListingApi(dateFrom: dateFrom, dateTo: dateTo) { data in
                if isFromSearch {
                    if searchText == "" {
                        self.listData = data ??  []
                        self.searchedData = data ?? []
                    } else {
                        self.listData = data?.map { order in
                            var filteredOrder = order
                            if let orderItems = order.orderItems {
                                let filteredItems = orderItems.filter { item in
                                    if let productName = item.productName {
                                        return productName.range(of: searchText, options: .caseInsensitive) != nil
                                    }
                                    return false
                                }
                                filteredOrder.orderItems = filteredItems.isEmpty ? nil : filteredItems
                            }
                            return filteredOrder
                        }.filter { order in
                            return order.orderItems != nil
                        } ?? []
                        self.searchedData = data?.map { order in
                            var filteredOrder = order
                            if let orderItems = order.orderItems {
                                let filteredItems = orderItems.filter { item in
                                    if let productName = item.productName {
                                        return productName.range(of: searchText , options: .caseInsensitive) != nil
                                    }
                                    return false
                                }
                                filteredOrder.orderItems = filteredItems.isEmpty ? nil : filteredItems
                            }
                            return filteredOrder
                        }.filter { order in
                            return order.orderItems != nil
                        } ?? []
                    }
                } else {
                    self.listData = data ?? [OrderListingModelBody]()
                    self.searchedData = data ?? [OrderListingModelBody]()
                }
                
               
                print(self.listData.count)
                
                if self.listData.count == 0 {
                    self.setNoDataMsg(text: self.backButton.isHidden == false ? "No Order\n Found" : "There are no orders yet", txtColor: "btnBgColor", imageName: self.backButton.isHidden == false ? "No Search data" : "image 37")
                    
                } else {
                    self.ordersTableView.backgroundView = nil
                }
                self.ordersTableView.reloadData()
            }
        case .canceled:
            canceledOrderViewModel.orderCancelListApi(dateFrom: dateFrom, dateTo: dateTo) { data in
                self.listData = data ?? [OrderListingModelBody]()
                self.searchedData = data ?? [OrderListingModelBody]()
                if self.listData.count == 0 {
                    self.setNoDataMsg(text: self.backButton.isHidden == false ? "No Order\n Found" : "There are no orders yet", txtColor: "btnBgColor", imageName: self.backButton.isHidden == false ? "No Search data" : "image 37")
                    
                }
                self.ordersTableView.reloadData()
            }
        case .returns:
            viewModel.orderReturnListingApi(dateFrom: dateFrom, dateTo: dateTo,showLoader: true,pageNumber: 1,totalItemPerPage: 50,isLoading: false) { resp in
                self.listData = resp ?? [OrderListingModelBody]()
                self.searchedData = resp ?? [OrderListingModelBody]()
                if resp?.count == 0 {
                    self.setNoDataMsg(text: self.backButton.isHidden == false ? "No Order\n Found" : "There are no orders yet", txtColor: "btnBgColor", imageName: self.backButton.isHidden == false ? "No Search data" : "image 37")
                    
                }else {
                    self.ordersTableView.backgroundView = nil
                }
                self.ordersTableView.reloadData()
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

//MARK: - EXTENSION TABLEVIEW DELEGATE , DATASOURCE
extension MyOrdersVC : UITableViewDelegate , UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return listData.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData[section].orderItems?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = ordersTableView.dequeueReusableCell(withIdentifier: "MyOrdersTVC") as! MyOrdersTVC
        
        if selectType == "seller" {} else {}
        
        
        //MARK: - set value
        if let orderNumber =  listData[indexPath.section].orderNo {
            cell.lblOrderNumber.text  = "#\(orderNumber)"
        }
        if let prouductImage = listData[indexPath.section].orderItems?[indexPath.row].productImage {
            cell.productImage.imageLoad2(imageUrl: prouductImage)
        }
        
        if let date = listData[indexPath.section].deliveryDate {
            cell.lblDate.text = date
        }
        if let productName = listData[indexPath.section].orderItems?[indexPath.row].productName {
            tranlateText(text: productName, label: cell.lblName)
        }
        
        if let price = listData[indexPath.section].orderItems?[indexPath.row].total{
            cell.lblPrice.text = "US $\(price)"
        }
        if let status = listData[indexPath.section].orderStatus {
            cell.buttonReviewBGview.isHidden = status == 2 ? false : true
            if status == 1 {
                cell.statuslbl.textColor = .green
                tranlateText(text: "In Progress", label: cell.statuslbl)
            }
            else if status == 0 {
                cell.statuslbl.textColor = .orange
                tranlateText(text: "Pending", label: cell.statuslbl)
               
                
            } else if status == 2 {
                cell.statuslbl.textColor  = AppColors.parrotColor.value
                tranlateText(text: "Delivered", label: cell.statuslbl)
                
            }
        }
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
                    self?.listApiCall()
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
extension MyOrdersVC {
    
    func setNoDataMsg(text:String,txtColor:String,imageName:String){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    self.ordersTableView.setNoDataImageMessage(translatedText ?? "", txtColor: UIColor(named: txtColor) ?? .white,imageName: imageName)
                }else {
                    self.ordersTableView.setNoDataImageMessage(text, txtColor: UIColor(named: txtColor) ?? .white,imageName: imageName)
                }
            }
        }
    }
    
    private func tranlateText(text: String,label: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { tranlateText, error in
            DispatchQueue.main.async {
                if error == nil {
                    label.text = tranlateText
                }else {
                    label.text = text
                }
            }
        }
    }
}
