//
//  AddOptionsVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit
import DropDown



class AddOptionsVC: UIViewController, UIColorPickerViewControllerDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var selectSizeTFT: CustomTextField!
    @IBOutlet weak var selectColorTFT: CustomTextField!
    @IBOutlet weak var selectProductTFT: CustomTextField!
    @IBOutlet weak var selectAmountTFT: CustomTextField!
    @IBOutlet weak var btnBack: UIButton!
    
    //MARK: - VARIABLES
    let dropDown = DropDown()
    private var listViewModel = GetProductListingViewModel()
    private var listData : [GetProductListingModelBody?] = []
    private var productArray = [String]()
    private var productID = [Int]()
    private var postModel = AddProductOptionViewModel()
    let sizeOptions = ["S", "M", "L", "XL", "XS", "XXS", "XXL"]
    var selectedSize: String?
    private var colourCode = ["#FF0000"," #FFA500","#FFFF00","#008000","#0000FF","#000000","#FFFFFF"]
    
    private var colourCodeString = String()
    private var productIDint = Int()
    var callBack : ((Int)->())?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.selectProductTFT.delegate = self
        self.selectColorTFT.delegate = self
        self.selectSizeTFT.delegate = self
        listApiCall()
        setDarkModelayout()
    }
    func presentColorPicker() {
        let colorPicker = UIColorPickerViewController()
        colorPicker.title = "Select Color"
        colorPicker.supportsAlpha = false
        colorPicker.delegate = self
        colorPicker.modalPresentationStyle = .popover
        colorPicker.modalTransitionStyle = .crossDissolve
        self.present(colorPicker, animated: true)
    }
    func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
        viewController.dismiss(animated: true)
    }
    
    func colorPickerViewController(_ viewController: UIColorPickerViewController, didSelect color: UIColor, continuously: Bool) {
        if let colourCodeString = color.colorCodeString {
            self.selectColorTFT.text = color.accessibilityName.capitalized
            self.colourCodeString = colourCodeString
            print(color.accessibilityName,colourCodeString)
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnPop(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnSave(_ sender: UIButton) {
        
        postApiCall()
    }
    
    @IBAction func btnSelectColor(_ sender: UIButton) {
        presentColorPicker()
//        dropDown.dataSource = ["Red","Orange","Yellow","Green","Blue","Black","White"]
//        dropDown.anchorView = selectColorTFT
//        dropDown.width = selectColorTFT.frame.width
//        dropDown.bottomOffset = CGPoint(x: 0, y: (selectColorTFT as AnyObject).frame.size.height)
//        dropDown.show()
//        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
//            guard let _ = self else { return }
//            self?.selectColorTFT.text = "\(item)"
//        }
    }
    
    @IBAction func btnSelectSize(_ sender: UIButton)  {
        dropDown.dataSource =  ["S","M","L","XL","XS","XXS","XXL"]
        dropDown.anchorView = selectSizeTFT
        dropDown.width = selectSizeTFT.frame.width
        dropDown.bottomOffset = CGPoint(x: 0, y: (selectSizeTFT as AnyObject).frame.size.height)
        dropDown.show()
        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard let _ = self else { return }
            self?.selectSizeTFT.text = "\(item) "
        }
    }
    }

//MARK: - ExtensionsUITextFieldDelegate
extension AddOptionsVC:UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == selectColorTFT {
            let dropDown = DropDown()
            dropDown.dataSource = ["Red","Orange","Yellow","Green","Blue","Black","White","Other"]
            dropDown.anchorView = selectColorTFT
            dropDown.width = selectColorTFT.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (selectColorTFT as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                if index == (dropDown.dataSource.count - 1){
                    self?.presentColorPicker()
                }else {
                    self?.selectColorTFT.text = "\(item)"
                    self?.colourCodeString = self?.colourCode[index] ?? ""
                }
                
            }
            return false
        }
        else  if textField == selectProductTFT {
            dropDown.dataSource = productArray
            dropDown.anchorView = selectProductTFT
            dropDown.width = selectProductTFT.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (selectProductTFT as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.selectProductTFT.text = "\(item) "
                self?.productIDint = self?.productID[index] ?? 0
            }
            return false
        } else  if textField == selectSizeTFT {
            dropDown.dataSource =  ["S","M","L","XL","XS","XXS","XXL"]
            dropDown.anchorView = selectSizeTFT
            dropDown.width = selectSizeTFT.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (selectSizeTFT as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.selectSizeTFT.text = "\(item) "
            }
            return false
        }
        return true
    }
}

//MARK: - API'S
extension AddOptionsVC {
    //List product
    private func listApiCall(){
        listViewModel.getProductListApi(subCategoryId: 0) { data in
            if let myProduct = data {
                for i in myProduct {
                    if  i.vendorID == Store.userDetails?.id {
                        self.listData = data ?? [GetProductListingModelBody?]()
                        self.productArray.append(i.name ?? "")
                        self.productID.append(i.id ?? 0)
                    }
                }
            }
        }
    }
    
    private func postApiCall(){
        if selectProductTFT.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select product", comment: ""))
        } else if selectColorTFT.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select color", comment: ""))
        } else if selectSizeTFT.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select size", comment: ""))
        } else if selectAmountTFT.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select amount", comment: ""))
        } else {
            postModel.addProductOption(name: selectProductTFT.text ?? "", color: selectColorTFT.text ?? "", colorCode: colourCodeString, size: selectSizeTFT.text ?? "", productId: productIDint,amount: selectAmountTFT.text ?? "") {
                self.callBack?(self.productIDint)
                self.navigationController?.popViewController(animated: true)
            }
        }
        
    }
    
    func setDarkModelayout(){
           if traitCollection.userInterfaceStyle == .dark {
             btnBack.tintColor = .white
           } else {
               btnBack.tintColor = .black
           }
       }
       override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
           super.traitCollectionDidChange(previousTraitCollection)
           if traitCollection.userInterfaceStyle == .dark {
               btnBack.tintColor = .white
           } else {
               btnBack.tintColor = .black
           }
       }
}
extension UIColor {
    var colorCodeString: String? {
        guard let components = self.cgColor.components else {
            return nil
        }
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        return String(format: "#%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
    }
}
