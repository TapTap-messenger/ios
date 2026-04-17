//
//  TaxCategoriesVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit
import SkeletonView

class TaxCategoriesVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var taxCategoriesTableView: UITableView!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = TaxCatViewModel()
    private var taxCateData : [TaxListModelBody]?
    private var taxCategoryNames : [String]?
    private var isAnimation = true
    
    //MARK:  - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    override func viewWillAppear(_ animated: Bool) {
        setup()
    }
    
    //MARK:  - FUNCTION
    private func setup(){
        addTaxCatApiCall()
        setDarkModelayout()
        taxCategoriesTableView.delegate = self
        taxCategoriesTableView.dataSource = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    //MARK:  - ACTION
    @IBAction func btnAdd(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddTaxCategoryVC") as! AddTaxCategoryVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {
        showSellerMenu()
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension TaxCategoriesVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 1
        }
        else {
            return self.taxCateData?.count ?? 0
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = taxCategoriesTableView.dequeueReusableCell(withIdentifier: "TaxCategoriesTVC") as! TaxCategoriesTVC
        
        //Set Animation
        if isAnimation {
            cell.backView.showAnimatedGradientSkeleton()
            cell.taxPercentageLbl.showAnimatedGradientSkeleton()
            cell.texTypeLbl.showAnimatedGradientSkeleton()
            cell.productCategory.showAnimatedGradientSkeleton()
            cell.btnDelete.showAnimatedGradientSkeleton()
        }
        else {
            cell.backView.hideSkeleton()
            cell.taxPercentageLbl.hideSkeleton()
            cell.texTypeLbl.hideSkeleton()
            cell.btnDelete.hideSkeleton()
            cell.productCategory.hideSkeleton()
            
            //set data
//            if let productName =  taxCateData?[indexPath.row].productName  {
//                cell.productNameLbl.text = "Product Name: \(productName)"
//            }
            cell.productNameLbl.text = ""
            if let productCategoryName = taxCateData?[indexPath.row].productCategoryName {
                cell.productCategory.text = "\(NSLocalizedString("Product Category:", comment: "")) \(productCategoryName)"
            }
            if let taxCategoryName = taxCateData?[indexPath.row].taxCategoryName {
                cell.texTypeLbl.text = "\(NSLocalizedString("Tax Category:", comment: "")) \(taxCategoryName)"
            }
            if let taxValue = taxCateData?[indexPath.row].taxValue {
                cell.taxPercentageLbl.text =  "\(NSLocalizedString("Tax Percentage:", comment: "")) \(taxValue)"
            }
        }
        
        //callBack
        cell.callBackDelete = {
            self.deleteTaxCategories(id: self.taxCateData?[indexPath.row].id ?? 0)
        }
        return cell
    }
}

//MARK: - API LIST
extension TaxCategoriesVC {
    private func addTaxCatApiCall(){
        viewModel.taxListApi { data in
            self.isAnimation = false
            self.taxCateData = data ?? [TaxListModelBody]()
            if self.taxCateData?.count == 0 {

            }
            else {

            }
            self.taxCategoriesTableView.reloadData()
        }
    }
    private func deleteTaxCategories(id:Int)
    {
        viewModel.deleteTaxApi(taxCategoryId: id) {
            self.addTaxCatApiCall()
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
