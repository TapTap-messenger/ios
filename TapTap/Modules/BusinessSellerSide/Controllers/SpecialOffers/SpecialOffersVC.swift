//
//  SpecialOffersVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit
import SkeletonView
class SpecialOffersVC: UIViewController, UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var dateFromTF: CustomTextField!
    @IBOutlet weak var dateToTF: CustomTextField!
    @IBOutlet weak var specialTableView: UITableView!
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    let datePicker = UIDatePicker()
    let datePicker2 = UIDatePicker()
    private var viewModelGet =  AddSpecialOfferViewModel()
    private var listData:  [GetSpecialOfferListingBody]?
    private var isAnimation = true
    var dateFrom = Int()
    var dateTo = Int()
  
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        specialTableView.delegate  = self
        specialTableView.dataSource = self
        dateToTF.delegate = self
        dateFromTF.delegate = self
        showDatePicker2()
        showDatePicker()
        setDarkModelayout()
        
        //        getApiCall()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getApiCall(dateFrom: 0, dateTo: 0)
    }
    //MARK: - ACTION
    @IBAction func btnAddOffers(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddSpecialOffersVC") as! AddSpecialOffersVC
        vc.isFrom = .addNew
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {
        //        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        //        self.navigationController?.popViewController(animated: false)
        showSellerMenu()
    }
    
    
    @IBAction func btnSearch(_ sender: UIButton) {
        if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDatefrom.rawValue, comment: ""))
        }else if dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDateTo.rawValue, comment: ""))
        }else {
            getApiCall(dateFrom: dateFrom, dateTo: dateTo)
        }
    }
    
    //MARK: - FUNCTIONS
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
        dateToTF.text = ""

        datePicker2.minimumDate = datePicker.date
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
        dateToTF.inputView = datePicker2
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
        self.view.endEditing(true)
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE , DATDSOURE
extension SpecialOffersVC : UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 1
        }
        else {
            return  listData?.count ?? 0
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = specialTableView.dequeueReusableCell(withIdentifier: "SpecialOffersTVC") as! SpecialOffersTVC
        //set animation
       
        if isAnimation {
            rootView.isUserInteractionEnabled = false
            cell.productImage?.showAnimatedGradientSkeleton()
            cell.productName.showAnimatedGradientSkeleton()
            cell.originalPriceLbl.showAnimatedGradientSkeleton()
            cell.endDateLbl.showAnimatedGradientSkeleton()
            cell.startDateLbl.showAnimatedGradientSkeleton()
            cell.backView.showAnimatedGradientSkeleton()
            cell.btnEdit.showAnimatedGradientSkeleton()
            cell.btnDelete.showAnimatedGradientSkeleton()
        }
        else {
            rootView.isUserInteractionEnabled = true
            cell.productImage?.hideSkeleton()
            cell.productName.hideSkeleton()
            cell.originalPriceLbl.hideSkeleton()
            cell.endDateLbl.hideSkeleton()
            cell.startDateLbl.hideSkeleton()
            cell.backView.hideSkeleton()
            cell.btnEdit.hideSkeleton()
            cell.btnDelete.hideSkeleton()
            
            //set data
            if let imageProduct = listData?[indexPath.row].image {
                cell.productImage.imageLoad2(imageUrl: imageProduct)
            }
            if let productName = listData?[indexPath.row].productName {
                cell.productName.text = productName
            }
            if let orignalPirce = listData?[indexPath.row].amount {
                cell.originalPriceLbl.text = "$\(orignalPirce)"
            }
            if let startDate = listData?[indexPath.row].startDate {
                cell.startDateLbl.text = "\(getDateFromTimeStamp(timeInterval: Double(startDate)))"
            }
            if let endDate = listData?[indexPath.row].endDate {
                cell.endDateLbl.text = "\(getDateFromTimeStamp(timeInterval: Double(endDate)))"
            }
            if let specialOfferPirce = listData?[indexPath.row].specialoffer {
                cell.specialOfferLbl.text = "$\(specialOfferPirce)"
            }
        }
        //set data
//        cell.productName.text = ""
//        cell.specialOfferLbl.text = ""
        
        //Set tag
        cell.btnDelete.tag = indexPath.row
        cell.btnEdit.tag = indexPath.row
        
        //signing tags
        cell.btnDelete.addTarget(self, action: #selector(btndelete), for: .touchUpInside)
        cell.btnEdit.addTarget(self, action: #selector(btnedit), for: .touchUpInside)
        return cell
    }
    
    @objc func btndelete(sender:UIButton){
        
        if let id = listData?[sender.tag].id{
            CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure you want to delete this offer?", comment: "")) { yess in
                self.viewModelGet.deleteSplOffer(id: id) {
                    self.listData?.remove(at: sender.tag)
                    self.specialTableView.reloadData()
                }
            } CancelMove: { nooo in
                print("Cancel")
            }
        }
        
    }
    
    @objc func btnedit(sender:UIButton){
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddSpecialOffersVC") as! AddSpecialOffersVC
        vc.isFrom = .edit
        vc.editBody = self.listData?[sender.tag]
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

//MARK: - API'S
extension SpecialOffersVC {
    //get data for list
    private func getApiCall(dateFrom:Int, dateTo:Int){
        self.rootView.isUserInteractionEnabled = false
        viewModelGet.getSpecialofferlistingApi(startDate:dateFrom,endDate: dateTo) { data in
            self.isAnimation = false
            self.rootView.isUserInteractionEnabled = true
            self.listData = data
            
            if data?.count == 0 {
                self.specialTableView.setNoDataMessage("No special offer found", txtColor: .white)
            }else {
                self.specialTableView.backgroundView = nil
            }
            
            self.specialTableView.reloadData()
        }
    }
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
        } else {
            backLogo.tintColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
        } else {
            backLogo.tintColor = .black
        }
    }
    
}


func getDateFromTimeStamp(timeInterval:Double) -> String {
    print("time interval is \(timeInterval)")
    
    let date = Date(timeIntervalSince1970: timeInterval)
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "dd-MMM-yyyy"
    let dateString = dateFormatter.string(from: date)
    return dateString
}

func getDateTimeForChat(timeInterval:Double) -> String {
    let date = Date(timeIntervalSince1970: timeInterval)
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "EEEE dd/MM/yyyy HH:mm"
    let dateString = dateFormatter.string(from: date)
    return dateString
}

func getDateTimeForTransaction(timestamp:Double) -> String {
    let date = Date(timeIntervalSince1970: timestamp)
    let formatter = DateFormatter()
    formatter.dateFormat = "MMM d 'at' h:mm a"
    formatter.amSymbol = "AM"
    formatter.pmSymbol = "PM"
    formatter.locale = Locale(identifier: "en_US_POSIX")
    let formattedDate = formatter.string(from: date)
    return formattedDate
}

func dateFromTimestamp(_ timestamp: TimeInterval) -> Date {
    return Date(timeIntervalSince1970: timestamp)
}

func checkDate(_ date: Date) -> String {
    let calendar = Calendar.current
    let dateFormatter = DateFormatter()
    if calendar.isDateInToday(date) {
        return "Today"
    } else if calendar.isDateInYesterday(date) {
        return "Yesterday"
    } else {
        dateFormatter.dateFormat = "MMM d, yyyy"
        let dateString = dateFormatter.string(from: date)
        return dateString
    }
}
