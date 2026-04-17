//
//  AddDiscountOnProductVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit
import DropDown
import SkeletonView

class AddDiscountOnProductVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productNameTF: CustomTextField!
    @IBOutlet weak var categgoryTF: CustomTextField!
    @IBOutlet weak var startDateTF: CustomTextField!
    @IBOutlet weak var endDateTF: CustomTextField!
    @IBOutlet weak var discountAmountTF: CustomTextField!
    @IBOutlet weak var minimumQuantityTF: CustomTextField!
    @IBOutlet weak var orignalPriceTF: CustomTextField!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    enum screenType{
        case addNew
        case edit
    }
    let dropDown = DropDown()
    private var listViewModel = GetProductListingViewModel()
    private var listData : [GetProductListingModelBody?] = []
    private var productArray = [String]()
     var timePickerView = UIDatePicker()
    var timePickerView2 = UIDatePicker()
    var startDate = Int()
    var endDate = Int()
    var categoryId = Int()
    var productId = Int()
    var isFrom : screenType = .addNew
    var editBody : VolumeDiscountListingModelBody?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        self.orignalPriceTF.isUserInteractionEnabled = false
        self.categgoryTF.isUserInteractionEnabled = false
        discountAmountTF.keyboardType = .numberPad
        minimumQuantityTF.keyboardType = .numberPad
        setDarkModelayout()
        if isFrom == .edit{
            setUpEditData()
        }
        
    }
    
    func setUpEditData(){

        
        self.productId = editBody?.productID ?? 0
        self.productNameTF.text = editBody?.productName ?? ""
        self.categoryId = editBody?.categoryID ?? 0
        self.categgoryTF.text = editBody?.categoryName ?? ""
        self.orignalPriceTF.text = editBody?.productPrice ?? ""
        self.startDate = editBody?.startDate ?? 0
        self.endDate = editBody?.endDate ?? 0
        self.startDateTF.text = "\(getDateFromTimeStamp(timeInterval: Double(editBody?.startDate ?? 0)))"
        self.endDateTF.text = "\(getDateFromTimeStamp(timeInterval: Double(editBody?.endDate ?? 0)))"
        self.discountAmountTF.text = editBody?.discountAmount?.description ?? ""
        self.minimumQuantityTF.text = editBody?.minQuantity?.description ?? ""

    }
    
    
    //MARK: - FUNCTION
    private func setup(){
        productNameTF.delegate = self
        categgoryTF.delegate = self
//        productNameTF.showAnimatedGradientSkeleton()
//        categgoryTF.showAnimatedGradientSkeleton()
//        startDateTF.showAnimatedGradientSkeleton()
//        endDateTF.showAnimatedGradientSkeleton()
//        discountAmountTF.showAnimatedGradientSkeleton()
//        minimumQuantityTF.showAnimatedGradientSkeleton()
//        self.orignalPriceTF.showAnimatedGradientSkeleton()
        listApiCall()
        showDatePicker()
    }
    
    
    func addNewDiscount(){
        listViewModel.addVolumeDiscount(name: productNameTF.text ?? "", categoryId: self.categoryId, originalAmount: orignalPriceTF.text ?? "", startDate: startDate, endDate: endDate, discountAmount: discountAmountTF.text ?? "", minQuantity: minimumQuantityTF.text ?? "", productId: productId) {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func editDiscount(){
        listViewModel.EditVolumeDiscount(id:editBody?.id ?? 0,name: productNameTF.text ?? "", categoryId: self.categoryId, originalAmount: orignalPriceTF.text ?? "", startDate: startDate, endDate: endDate, discountAmount: discountAmountTF.text ?? "", minQuantity: minimumQuantityTF.text ?? "", productId: productId) {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    
    //MARK: - FUNCTIONS
    func showDatePicker(){
        //Formate Date
        startDateTF.delegate = self
        endDateTF.delegate = self
        
        timePickerView.datePickerMode = .date
        if #available(iOS 13.4, *) {
            timePickerView.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        startDateTF.inputView = timePickerView
        timePickerView.addTarget(self, action: #selector(handleTimePicker(sender:)), for: .valueChanged)
        
        
        timePickerView2.datePickerMode = .date
        if #available(iOS 13.4, *) {
            timePickerView2.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        endDateTF.inputView = timePickerView2
        timePickerView2.addTarget(self, action: #selector(handleTimePicker2(sender:)), for: .valueChanged)
    }
    
    @objc func handleTimePicker(sender: UIDatePicker) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd-MMM-yyyy"
        startDate = Int(sender.date.timeIntervalSince1970)
        startDateTF.text = dateFormatter.string(from: sender.date)
        }
    @objc func handleTimePicker2(sender: UIDatePicker) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd-MMM-yyyy"
        endDate = Int(sender.date.timeIntervalSince1970)
        endDateTF.text = dateFormatter.string(from: sender.date)
        }
    @objc func cancelDatePicker(){
        self.view.endEditing(true)
    }

    
    
    //MARK: - ACTION
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnSave(_ sender: UIButton) {
        if isFrom == .addNew{
            addNewDiscount()
        }else {
            editDiscount()
        }
        
    }
}

//MARK: - ExtensionsUITextFieldDelegate
extension AddDiscountOnProductVC:UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        
        if textField == productNameTF {
            dropDown.dataSource = productArray
            dropDown.anchorView = productNameTF
            dropDown.width = productNameTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (productNameTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.productNameTF.text = "\(item) "
                self?.orignalPriceTF.text =  "$ \(String(describing: self?.listData[index]?.mrp ?? "0"))"
                self?.categgoryTF.text = self?.listData[index]?.categoryName
                self?.categoryId = self?.listData[index]?.categoryID ?? 0
                self?.productId = self?.listData[index]?.id ?? 0
            }
            return false
        }
        else  if textField == categgoryTF {
//            dropDown.dataSource = ["a1","b2","c3"]
//            dropDown.anchorView = categgoryTF
//            dropDown.width = categgoryTF.frame.width
//            dropDown.bottomOffset = CGPoint(x: 0, y: (categgoryTF as AnyObject).frame.size.height)
//            dropDown.show()
//            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
//                guard let _ = self else { return }
//                self?.categgoryTF.text = "\(item)"
//            }
            return false
        }
        return true
    }
}

//MARK: - API'S
extension AddDiscountOnProductVC {
    private func listApiCall(){
          listViewModel.getProductListApi(subCategoryId: 0) { data in
              if let myProduct = data {
                  for i in myProduct {
                      if i.vendorID == Store.userDetails?.id {
                          print("true")
                          self.listData = data ?? [GetProductListingModelBody?]()
                          self.productArray.append(i.name ?? "")
//                          self.productID.append(i.id ?? 0)
                      }
                     
                  }
//                  self.productNameTF.hideSkeleton()
//                  self.categgoryTF.hideSkeleton()
//                  self.startDateTF.hideSkeleton()
//                  self.endDateTF.hideSkeleton()
//                  self.discountAmountTF.hideSkeleton()
//                  self.orignalPriceTF.hideSkeleton()
//                  self.minimumQuantityTF.hideSkeleton()
              }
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
