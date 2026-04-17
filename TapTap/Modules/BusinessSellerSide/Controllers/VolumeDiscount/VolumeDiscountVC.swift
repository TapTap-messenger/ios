//
//  VolumeDiscountVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit
import SkeletonView
class VolumeDiscountVC: UIViewController, UITextFieldDelegate {
    
    //MARK:  - OUTLETS
    @IBOutlet weak var dateFromTF: CustomTextField!
    @IBOutlet weak var dateToTF: CustomTextField!
    @IBOutlet weak var volumeDiscountTableView: UITableView!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLE
    let datePicker = UIDatePicker()
    private var viewModel = VolumeDisscountViewModel()
    private var listData: [VolumeDiscountListingModelBody]? = []
    private var isAnimation = true
    var startDate = Int()
    var endDate = Int()
    let timePickerView = UIDatePicker()
    let timePickerView2 = UIDatePicker()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setDarkModelayout()
        showDatePicker()
        dateToTF.delegate = self
        dateFromTF.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getApiCall(dateFrom: 0, dateTo: 0)
    }
    
    deinit{
        NotificationCenter.default.removeObserver(self)
    }
    
    //MARK: - FUNCTIONS
    func showDatePicker(){
        //Formate Date
        dateFromTF.delegate = self
        dateToTF.delegate = self
        
        timePickerView.datePickerMode = .date
        if #available(iOS 13.4, *) {
            timePickerView.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        dateFromTF.inputView = timePickerView
        timePickerView.addTarget(self, action: #selector(handleTimePicker(sender:)), for: .valueChanged)
        
        
        timePickerView2.datePickerMode = .date
        if #available(iOS 13.4, *) {
            timePickerView2.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        dateToTF.inputView = timePickerView2
        timePickerView2.addTarget(self, action: #selector(handleTimePicker2(sender:)), for: .valueChanged)
    }
    
    @objc func handleTimePicker(sender: UIDatePicker) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MMM-yyyy"
        startDate = Int(sender.date.timeIntervalSince1970)
        dateFromTF.text = dateFormatter.string(from: sender.date)
    }
    @objc func handleTimePicker2(sender: UIDatePicker) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd-MMM-yyyy"
        endDate = Int(sender.date.timeIntervalSince1970)
        dateToTF.text = dateFormatter.string(from: sender.date)
        }
    @objc func cancelDatePicker(){
        self.view.endEditing(true)
    }
    //MARK: - ACTION
    @IBAction func btnAddDiscount(_ sender: Any) {
        let vc =  storyboard?.instantiateViewController(withIdentifier: "AddDiscountOnProductVC") as! AddDiscountOnProductVC
        vc.isFrom = .addNew
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnSideMenu(_ sender: Any) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
//        self.navigationController?.popViewController(animated: false)
        showSellerMenu()
    }
    
    @IBAction func btnSearch(_ sender: Any) {
        if dateFromTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDatefrom.rawValue, comment: ""))
        }else if dateToTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDateTo.rawValue, comment: ""))
        }else {
            getApiCall(dateFrom: startDate, dateTo: endDate)
        }
    }
    @objc func btndelete(sender:UIButton){
        
        if let id = listData?[sender.tag].id{
            CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure you want to delete this volume discount?", comment: "")) { yess in
                self.viewModel.deleteVolDiscount(id: id) {
                    self.listData?.remove(at: sender.tag)
                    self.volumeDiscountTableView.reloadData()
                }
            } CancelMove: { nooo in
                print("Cancel")
            }
        }
    }
    
    @objc func btnedit(sender:UIButton){
        let vc =  storyboard?.instantiateViewController(withIdentifier: "AddDiscountOnProductVC") as! AddDiscountOnProductVC
        vc.isFrom = .edit
        vc.editBody = self.listData?[sender.tag]
        self.navigationController?.pushViewController(vc, animated: false)
    }

}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension VolumeDiscountVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 1
        }
        else {
            return listData?.count ?? 0
            }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = volumeDiscountTableView.dequeueReusableCell(withIdentifier: "VolumeDiscountTVC") as! VolumeDiscountTVC
        
        //set animation
        if isAnimation {
            cell.lblName.showAnimatedGradientSkeleton()
            cell.lblMinOrderQuantity.showAnimatedGradientSkeleton()
            cell.lblMinOrderQuantityAns.showAnimatedGradientSkeleton()
            cell.lblDiscount.showAnimatedGradientSkeleton()
            cell.lblDiscountAns.showAnimatedGradientSkeleton()
            cell.lblStartDate.showAnimatedGradientSkeleton()
            cell.lblStartDateAns.showAnimatedGradientSkeleton()
            cell.lblEndDate.showAnimatedGradientSkeleton()
            cell.lblEndDateAns.showAnimatedGradientSkeleton()
            cell.backView.showAnimatedGradientSkeleton()
            cell.btnEdit.showAnimatedGradientSkeleton()
            cell.btnDelete.showAnimatedGradientSkeleton()
        }
        else {
            cell.lblName.hideSkeleton()
            cell.lblMinOrderQuantity.hideSkeleton()
            cell.lblMinOrderQuantityAns.hideSkeleton()
            cell.lblDiscount.hideSkeleton()
            cell.lblDiscountAns.hideSkeleton()
            cell.lblStartDate.hideSkeleton()
            cell.lblStartDateAns.hideSkeleton()
            cell.lblEndDate.hideSkeleton()
            cell.lblEndDateAns.hideSkeleton()
            cell.backView.hideSkeleton()
            cell.btnEdit.hideSkeleton()
            cell.btnDelete.hideSkeleton()
            
            // set data
            if let name = listData?[indexPath.row].name {
                cell.lblName.text = name
            }
            if let minQuantity = listData?[indexPath.row].minQuantity {
                cell.lblMinOrderQuantityAns.text = "\(minQuantity)"
            }
            if let discountAmount = listData?[indexPath.row].discountAmount {
                cell.lblDiscountAns.text = "\(discountAmount)"
            }
            if let startDate = listData?[indexPath.row].startDate {
                cell.lblStartDateAns.text = "\(getDateFromTimeStamp(timeInterval: Double(startDate)))"
            }
            if let endDate = listData?[indexPath.row].endDate {
                cell.lblEndDateAns.text = "\(getDateFromTimeStamp(timeInterval: Double(endDate)))"
            }
            
            cell.btnDelete.tag = indexPath.row
            cell.btnEdit.tag = indexPath.row
            
            //signing tags
            cell.btnDelete.addTarget(self, action: #selector(btndelete), for: .touchUpInside)
            cell.btnEdit.addTarget(self, action: #selector(btnedit), for: .touchUpInside)
            
        }
        return cell
    }
}

//MARK: - API'S
extension VolumeDiscountVC {
    
    private func getApiCall(dateFrom:Int, dateTo:Int){
        self.volumeDiscountTableView.delegate = self
        self.volumeDiscountTableView.dataSource = self
        viewModel.getVolumeDiscountListingApi(dateFrom:dateFrom,dateTo: dateTo) { data in
            self.isAnimation = false
            self.listData = data
            self.volumeDiscountTableView.reloadData()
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
