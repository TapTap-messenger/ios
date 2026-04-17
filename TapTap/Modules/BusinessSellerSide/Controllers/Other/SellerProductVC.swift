//
//  SellerProductVC.swift
//  TapTap
//
//  Created by cql199 on 22/07/22.
//

import UIKit
import SkeletonView
class SellerProductVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var tfSearch: UITextField!
    
    //MARK: - VARIABLES
    private var listViewModel = GetProductListingViewModel()
    private var listData : [GetProductListingModelBody?]?
    private var isAnimation = true
    private var clientList : [GetProductListingModelBody?]?
    private var filterClientList : [GetProductListingModelBody?]?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        tfSearch.delegate = self
        listApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func btnAddNewProduct(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "CustomProductSetupVC") as! CustomProductSetupVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func POP(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

//MARK: - TABLEVIEW DELEGATE , DATASOURCE
extension SellerProductVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 1
        }
        else {
            return self.filterClientList?.count ?? 0
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tblVw.dequeueReusableCell(withIdentifier: "SellerProductTVC") as! SellerProductTVC
        //Set animation
        if isAnimation {
            rootView.isUserInteractionEnabled = false
            cell.backView.showAnimatedGradientSkeleton()
            cell.lblName.showAnimatedGradientSkeleton()
            cell.lblPrice.showAnimatedGradientSkeleton()
            cell.lblBrandName.showAnimatedGradientSkeleton()
            cell.lblQty.showAnimatedGradientSkeleton()
            cell.lblProductType.showAnimatedGradientSkeleton()
        }
        else {
            cell.backView.hideSkeleton()
            cell.lblName.hideSkeleton()
            cell.lblPrice.hideSkeleton()
            cell.lblBrandName.hideSkeleton()
            cell.lblQty.hideSkeleton()
            cell.lblProductType.hideSkeleton()
            rootView.isUserInteractionEnabled = true
            
            //Set data
            if let productImage = self.filterClientList?[indexPath.row]?.image {
                cell.imageProduct.imageLoad2(imageUrl: productImage)
            }
            if let productName = self.filterClientList?[indexPath.row]?.name {
                cell.lblName.text = productName
            }
            if let productPrice = self.filterClientList?[indexPath.row]?.netamount {
                cell.lblPrice.text = "\(NSLocalizedString("Price:", comment: "")) $\(productPrice)"
            }
            if let productQty = self.filterClientList?[indexPath.row]?.quantity {
                cell.lblQty.text = "\(NSLocalizedString("Qty:", comment: "")) \(productQty)"
            }
            if let productBrand = self.filterClientList?[indexPath.row]?.brandName {
                cell.lblBrandName.text = "\(NSLocalizedString("Brand:", comment: "")) \(productBrand)"
            }
            if let productType = self.filterClientList?[indexPath.row]?.productType {
                if productType == 1 {
                    cell.lblProductType.text = "\(NSLocalizedString("Product type:", comment: "")) \(NSLocalizedString("Physical", comment: ""))"
                }
                else {
                    cell.lblProductType.text = "\(NSLocalizedString("Product type:", comment: "")) \(NSLocalizedString("Digital", comment: ""))"
                }
            }
        }
        return cell
    }
}

//MARK: - API'S
extension SellerProductVC {
    //List product
    private func listApiCall(){
        listViewModel.getProductListApi(subCategoryId: 0) { data in
            self.isAnimation = false
            self.rootView.isUserInteractionEnabled = true
            if let myProduct = data {
                for i in myProduct {
                    if  i.vendorID == Store.userDetails?.id {
                        self.listData = data ?? [GetProductListingModelBody?]()
                        self.clientList = data ??  [GetProductListingModelBody?]()
                        self.filterClientList = data ?? [GetProductListingModelBody?]()
                    }
                }
            }
            self.tblVw.reloadData()
        }
    }}

//MARK: - TEXTFEILD DELEGATE
extension SellerProductVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if let text = textField.text,
           let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange,
                                                       with: string)
            if updatedText == "" {
                self.filterClientList = self.clientList
            } else {
                self.filterClientList = clientList?.filter{($0?.name ?? "").lowercased()
                    .contains(text.lowercased())}
            }
            self.tblVw.reloadData()
        }
        return true
    }
}
