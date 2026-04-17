//
//  ProductInventoryReportVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class ProductInventoryReportVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productReportTableView: UITableView!
    @IBOutlet weak var menuBtn : UIButton!
    
    //MARK: - VARIABLES
    private var listViewModel = GetProductListingViewModel()
    private var listData : [GetProductListingModelBody?]?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        productReportTableView.delegate = self
        productReportTableView.dataSource = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    //MARK: - FUNCTION
    private func setup(){
        productReportTableView.delegate = self
        productReportTableView.dataSource = self
        setDarkModelayout()
        listApiCall()
       
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: Any) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE , DATASOURCE
extension ProductInventoryReportVC: UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData?.count ?? 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = productReportTableView.dequeueReusableCell(withIdentifier: "ProductInventoryReportTVC")as! ProductInventoryReportTVC
        
        //set data
        if let name = listData?[indexPath.row]?.name {
            cell.lblName.text = name
        }
        if let numberSold = listData?[indexPath.row]?.cartQty {
            cell.lblTotalCount.text = "\(numberSold)"
        }
        if let earning = listData?[indexPath.row]?.mrp {
            cell.lblTotalEarning.text = "$ \(earning)"
        }
        if let date = listData?[indexPath.row]?.created {
            cell.lblDate.text = "\(date)"
        }
        return cell
    }
}

//MARK: - API'S
extension ProductInventoryReportVC {
    //List product
    private func listApiCall(){
        listViewModel.getProductListApi(subCategoryId: 0) { data in
            if let myProduct = data {
                for i in myProduct {
                    if  i.vendorID == Store.userDetails?.id {
                        self.listData = data ?? [GetProductListingModelBody?]()
                    }
                }
            }
            self.productReportTableView.reloadData()
        }
    }
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
              menuBtn.tintColor = .white
          } else {
              menuBtn.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              menuBtn.tintColor = .white
          } else {
              menuBtn.tintColor = .black
          }
      }

}
