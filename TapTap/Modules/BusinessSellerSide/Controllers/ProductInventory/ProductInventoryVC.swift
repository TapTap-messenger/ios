//
//  ProductInventoryVC.swift
//  TapTap
//
//  Created by cql199 on 22/07/22.
//
import Foundation
import UIKit
import SkeletonView
class ProductInventoryVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet weak var tfSearch: UITextField!
    @IBOutlet weak var btnLogo: UIButton!
    
    //MARK: - VARIABLES
    private var listViewModel = GetProductListingViewModel()
    private var listData = [GetProductListingModelBody?]()
    private var isAnimation = true
    private var clientList = [GetProductListingModelBody?]()
    private var filterClientList = [GetProductListingModelBody?]()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setDarkModelayout()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setup()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    //MARK: - FUNCTION
    private func setup(){
        tfSearch.delegate = self
        listApiCall()
    }
    
    //MARK:  - ACTION
    @IBAction func btnSideMenu(_ sender: UIButton) {
        showSellerMenu()
        // NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
    }
    @IBAction func addProductBtn(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "CustomProductSetupVC") as! CustomProductSetupVC
        AddProductSingleTon.shared.reset()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnMyProduct(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "SellerProductVC") as! SellerProductVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func btnDelete(_ sender: UIButton){
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this product?", comment: "")) { yess in
            print("yes tapped")
            if let productId = self.filterClientList[sender.tag]?.id {
                self.listViewModel.deleteProduct(productId) {
                    self.listApiCall()
                }
            }
            
        } CancelMove: { noooo in
            print("NO tapped")
        }
    }
    
    @objc func btnEdit(_ sender: UIButton){
        let vc = storyboard?.instantiateViewController(withIdentifier: "CustomProductSetupVC") as! CustomProductSetupVC
        AddProductSingleTon.shared.reset()
        vc.productBody = self.filterClientList[sender.tag]
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension ProductInventoryVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 3
        }
        else {
            if self.filterClientList.count == 0 {
                self.tblView.setNoDataMessage("No result found", txtColor: .white)
            } else {
                return self.filterClientList.count
            }
        }
        return 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tblView.dequeueReusableCell(withIdentifier: "ProductInventoryTVC") as! ProductInventoryTVC
        
        //Set animation
        if isAnimation {
            rootView.isUserInteractionEnabled = false
            cell.backView.showAnimatedGradientSkeleton()
            cell.lblName.showAnimatedGradientSkeleton()
            cell.lblPrice.showAnimatedGradientSkeleton()
            cell.lblBrandName.showAnimatedGradientSkeleton()
            cell.lblQty.showAnimatedGradientSkeleton()
            cell.lblProductType.showAnimatedGradientSkeleton()
            cell.btnEdit.showAnimatedGradientSkeleton()
            cell.btnDelete.showAnimatedGradientSkeleton()
        }
        else {
            cell.btnEdit.hideSkeleton()
            cell.btnDelete.hideSkeleton()
            cell.backView.hideSkeleton()
            cell.lblName.hideSkeleton()
            cell.lblPrice.hideSkeleton()
            cell.lblBrandName.hideSkeleton()
            cell.lblQty.hideSkeleton()
            cell.lblProductType.hideSkeleton()
            rootView.isUserInteractionEnabled = true
            
            //Set data
            if let productImage = self.filterClientList[indexPath.row]?.productImages?.first {
                cell.imageProduct.imageLoad2(imageUrl: productImage.image ?? "")
            }
            if let productName = self.filterClientList[indexPath.row]?.name {
                cell.lblName.text = productName
            }
            if let productPrice = self.filterClientList[indexPath.row]?.netamount {
                cell.lblPrice.text = "\(NSLocalizedString("Price:", comment: "")) $\(productPrice)"
            }
            if let productQty = self.filterClientList[indexPath.row]?.quantity {
                cell.lblQty.text = "\(NSLocalizedString("Qty:", comment: "")) \(productQty)"
            }
            if let productBrand = self.filterClientList[indexPath.row]?.brandName {
                cell.lblBrandName.text = "\(NSLocalizedString("Brand:", comment: "")) \(productBrand)"
            }
            if let productType = self.filterClientList[indexPath.row]?.productType {
                if productType == 1 {
                    cell.lblProductType.text = "\(NSLocalizedString("Product type:", comment: "")) \(NSLocalizedString("Physical", comment: ""))"
                }
                else {
                    cell.lblProductType.text = "\(NSLocalizedString("Product type:", comment: "")) \(NSLocalizedString("Digital", comment: ""))"
                }
            }
            
            cell.btnEdit.tag = indexPath.row
            cell.btnDelete.tag = indexPath.row
            cell.btnEdit.addTarget(self, action: #selector(btnEdit(_:)), for: .touchUpInside)
            cell.btnDelete.addTarget(self, action: #selector(btnDelete(_:)), for: .touchUpInside)
        }
        return cell
    }
}

//MARK: - API'S
extension ProductInventoryVC {
    //List product
    private func listApiCall(){
        listViewModel.getProductListApi(subCategoryId: 0) { data in
            self.rootView.isUserInteractionEnabled = true
            self.isAnimation = false
            if let myProduct = data {
                for i in myProduct {
                    if  i.vendorID == Store.userDetails?.id {
                        self.listData = data ?? [GetProductListingModelBody?]()
                        self.clientList = data ??  [GetProductListingModelBody?]()
                        self.filterClientList = data ?? [GetProductListingModelBody?]()
                    }
                }
            }
            self.tblView.reloadData()
        }
    }}

//MARK: - TEXTFEILD DELEGATE
extension ProductInventoryVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if let text = textField.text,
           let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange,
                                                       with: string)
            if updatedText == "" {
                self.filterClientList = self.clientList
            } else {
                self.filterClientList =  clientList.filter({ val in
                    val?.name?.lowercased().contains(updatedText.lowercased()) as? Bool ?? false
                })
            }
            self.tblView.reloadData()
        }
        return true
    }
    //DARK MODE
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            btnLogo.tintColor = .white
        } else {
            btnLogo.tintColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnLogo.tintColor = .white
        } else {
            btnLogo.tintColor = .black
        }
    }
    
}
