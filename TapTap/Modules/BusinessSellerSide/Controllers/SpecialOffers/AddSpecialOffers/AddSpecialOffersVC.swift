//
//  AddSpecialOffersVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit
import DropDown
class AddSpecialOffersVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productNameTF: CustomTextField!
    @IBOutlet weak var categoryTF: CustomTextField!
    @IBOutlet weak var imageImg: UIImageView!
    @IBOutlet weak var tfTiltle: CustomTextField!
    @IBOutlet weak var tfStartDate: CustomTextField!
    @IBOutlet weak var tfPrice: CustomTextField!
    @IBOutlet weak var tfEndDate: CustomTextField!
    @IBOutlet weak var tfSpecialOffer: CustomTextField!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    enum screenType{
        case addNew
        case edit
    }
    
    let dropDown = DropDown()
    private var productNameViewmodel = GetProductListingViewModel()
    private var dataList = [GetProductListingModelBody]()
    private var brandName = [String]()
    private var viewModelPost = AddSpecialOfferViewModel()
    private var productId = Int()
    private var categoryId = Int()
    let timePickerView = UIDatePicker()
    let timePickerView2 = UIDatePicker()
    var isImage = false
    var startDate = String()
    var endDate = String()
    var isFrom : screenType = .addNew
    var editBody : GetSpecialOfferListingBody?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        productNameTF.delegate = self
        categoryTF.delegate = self
        getDataApiCall()
        setDarkModelayout()
        // Set the delegate for text fields
        tfStartDate.delegate = self
        tfEndDate.delegate = self
        
        timePickerView.datePickerMode = .date
        if #available(iOS 13.4, *) {
            timePickerView.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        tfStartDate.inputView = timePickerView
        timePickerView.addTarget(self, action: #selector(handleTimePicker(sender:)), for: .valueChanged)
        
        
        timePickerView2.datePickerMode = .date
        if #available(iOS 13.4, *) {
            timePickerView2.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        tfEndDate.inputView = timePickerView2
        timePickerView2.addTarget(self, action: #selector(handleTimePicker2(sender:)), for: .valueChanged)

        if isFrom == .edit{
            setUpEditData()
        }
        
    }
    
    func setUpEditData(){
        
        self.tfTiltle.text = editBody?.title ?? ""
        self.productNameTF.text = editBody?.productName ?? ""
        self.categoryTF.text = editBody?.categoryName ?? ""
        self.productId = editBody?.productID ?? 0
        self.categoryId = editBody?.categoryID ?? 0
        self.tfPrice.text = editBody?.amount?.description ?? ""
        self.startDate = editBody?.startDate?.description ?? ""
        self.endDate = editBody?.endDate?.description ?? ""
        self.isImage = true
        self.tfSpecialOffer.text = editBody?.specialoffer?.description ?? ""
        self.imageImg.imageLoad2(imageUrl: editBody?.image ?? "")
        self.tfStartDate.text = "\(getDateFromTimeStamp(timeInterval: Double(editBody?.startDate ?? 0)))"
        self.tfEndDate.text = "\(getDateFromTimeStamp(timeInterval: Double(editBody?.endDate ?? 0)))"
    }
    
    
    @objc func handleTimePicker(sender: UIDatePicker) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd-MMM-yyyy"
        tfStartDate.text = dateFormatter.string(from: sender.date)
        self.startDate = String(sender.date.timeIntervalSince1970)
        }
    @objc func handleTimePicker2(sender: UIDatePicker) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd-MMM-yyyy"
        self.endDate = String(sender.date.timeIntervalSince1970)
        tfEndDate.text = dateFormatter.string(from: sender.date)
        }
    
    //MARK: - ACTION
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnSave(_ sender: Any) {
        if isFrom == .addNew {
            postApiCall()
        }else {
            EditpostApiCall()
        }

    }
    @IBAction func btnImagePicker(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.isImage = true
            self.imageImg.image = image
        }
    }
}


//MARK: - ExtensionsUITextFieldDelegate
extension AddSpecialOffersVC:UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == productNameTF {
            dropDown.dataSource = self.brandName
            dropDown.anchorView = productNameTF
            dropDown.width = productNameTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (productNameTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.categoryTF.text = self?.dataList[index].categoryName ?? ""
                self?.tfPrice.text = "$ \(self?.dataList[index].mrp ?? "")"
                self?.categoryId = self?.dataList[index].categoryID ?? 0
                self?.productId = self?.dataList[index].id ?? 0
                self?.productNameTF.text = "\(item) "
            }
            return false
        }
        //        else  if textField == categoryTF {
        //            dropDown.dataSource = ["a1","b2", "c3"]
        //            dropDown.anchorView = categoryTF
        //            dropDown.width = categoryTF.frame.width
        //            dropDown.bottomOffset = CGPoint(x: 0, y: (categoryTF as AnyObject).frame.size.height)
        //            dropDown.show()
        //            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
        //                guard let _ = self else { return }
        //                self?.categoryTF.text = "\(item) "
        //            }
        //            return false
        //        }
        return true
    }
}

//MARK: - API'S
extension AddSpecialOffersVC {
    private func getDataApiCall(){
        productNameViewmodel.getProductListApi(subCategoryId: 0) { data in
            self.dataList = data ??  [GetProductListingModelBody]()
            for i in self.dataList {
                if let brandNames = i.brandName {
                    self.brandName.append(brandNames)
                }
            }
        }
    }
    
    //Post api
    private func postApiCall(){
        viewModelPost.addSpecialOffer(title:tfTiltle.text ?? "", productId: productId, categoryId: categoryId, amount: tfPrice.text ?? "0", startDate: self.startDate, endDate: self.endDate, image: imageImg, isImage: self.isImage, specialoffer: tfSpecialOffer.text ?? "") {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func EditpostApiCall(){
        viewModelPost.editSpecialOffer(id:editBody?.id ?? 0,title:tfTiltle.text ?? "", productId: productId, categoryId: categoryId, amount: tfPrice.text ?? "0", startDate: self.startDate, endDate: self.endDate, image: imageImg, isImage: self.isImage, specialoffer: tfSpecialOffer.text ?? "") {
            self.navigationController?.popViewController(animated: true)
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
