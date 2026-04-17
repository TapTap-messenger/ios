//
//  AddTaxCategoryVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit
import DropDown
class AddTaxCategoryVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfProductName: CustomTextField!
    @IBOutlet weak var taxCategoryTF: CustomTextField!
    @IBOutlet weak var productCategoryTF: CustomTextField!
    @IBOutlet weak var tfTaxCategory: CustomTextField!
    @IBOutlet weak var tfTaxPercentage: CustomTextField!
    @IBOutlet weak var backLogo: UIButton!
    @IBOutlet weak var imgF: UIImageView!
    @IBOutlet weak var imgS: UIImageView!
    
    //MARK: - VARIABLES
    let dropDown = DropDown()
    private var viewModel = TaxCatViewModel()
    private var taxCateData = [TaxCategoryModelBody?]()
    private var taxCategoryNames = [String]()
    private var viewModel1 = UserSelectCategoryModel()
    private var dataList = [SelectedCategory]()
    private var catList = [String]()
    private var productCategoryId = [Int]()
    private var taxCategoryId = [Int]()
    private var taxCatId = Int()
    private var catId = Int()
    
    //MARK:  - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        tfTaxPercentage.keyboardType = .numberPad
    }
    
    //View Will appear
    override func viewWillAppear(_ animated: Bool) {
        taxCategoryTF.delegate = self
        productCategoryTF.delegate = self
        addTaxCatApiCall()
        listApiCall()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnSave(_ sender: UIButton) {
        postTaxDataApiCall()
        //       <#Eder code kr#>
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - FUNCTION
    private func setup(){
        
    }
}

//MARK: - ExtensionsUITextFieldDelegate
extension AddTaxCategoryVC:UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == taxCategoryTF {
            dropDown.dataSource = taxCategoryNames
            dropDown.anchorView = taxCategoryTF
            dropDown.width = taxCategoryTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (taxCategoryTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                //                self?.taxCategoryId =     self?.taxCateData[index]?.id ?? 0
                self?.taxCatId = self?.taxCategoryId[index] ?? 0
                self?.taxCategoryTF.text = "\(item)"
            }
            return false
        }
        else  if textField == productCategoryTF {
            dropDown.dataSource = self.catList
            dropDown.anchorView = productCategoryTF
            dropDown.width = productCategoryTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (productCategoryTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.catId = self?.productCategoryId[index] ?? 0
                self?.productCategoryTF.text = "\(item)"
            }
            return false
        }
        return true
    }
}

//MARK: - API'S
extension AddTaxCategoryVC {
    //Drop downData
    private func addTaxCatApiCall(){
        viewModel.taxCatApi { data in
            self.taxCateData = data ?? [TaxCategoryModelBody?]()
            for i in self.taxCateData {
                if let names  = i?.taxCategory {
                    self.taxCategoryNames.append(names)
                }
                if let ids = i?.id {
                    self.taxCategoryId.append(ids)
                }
            }
        }
    }
    private func listApiCall(){
        viewModel1.selectCategoryApi(categoryId: "") { data in
            self.dataList = data ?? [SelectedCategory]()
            for i in self.dataList {
                if let names = i.name {
                    self.catList.append(names)
                }
                if let namesIds = i.id {
                    self.productCategoryId.append(namesIds)
                }
            }
        }
    }
    
    //Post Tax data
    private func postTaxDataApiCall(){
        viewModel.taxCategoryadd(productName: tfProductName.text ?? "", productCategoryId:catId, taxCategoryId: taxCatId, taxValue: tfTaxPercentage.text ?? "0") {
            CommonUtilities.shared.showAlertSingleAction(message: NSLocalizedString("Please add your new product",comment: "")) { okTapped in
                let stryBoard = UIStoryboard(name: "Main", bundle: nil)
                let vc = stryBoard.instantiateViewController(withIdentifier: "CustomProductSetupVC") as! CustomProductSetupVC
                AddProductSingleTon.shared.reset()
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
            imgF.tintColor = .white
            imgS.tintColor = .white
        } else {
            backLogo.tintColor = .black
            imgF.tintColor = .black
            imgS.tintColor = .black
        }
    }
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            backLogo.tintColor = .white
            imgF.tintColor = .white
            imgS.tintColor = .white
        } else {
            backLogo.tintColor = .black
            imgF.tintColor = .black
            imgS.tintColor = .black
        }
    }
    
}
