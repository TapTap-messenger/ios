//
//  ProductOptionsVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class ProductOptionsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productTableView: UITableView!
    @IBOutlet weak var btnBack : UIButton!
    
    //MARK: - VARIABLES
    
    private var listModel = AddProductOptionViewModel()
    private var listData = [Productcolour]()
    private var color = [Color]()
    private var size: [Size]?
    private var totalCount = Int()
//    var productListing: ProductListing?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
       
        setDarkModelayout()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getListApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: Any) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
    @IBAction func btnAddOptions(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddOptionsVC") as! AddOptionsVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: - TABLEVIEW DELEGATE , DATASOURCE
extension ProductOptionsVC :  UITableViewDelegate ,UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return listData.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
        //(listData[section].color?.count ?? 0)  +  (listData[section].size?.count ?? 0)
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
       
        let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsHeader") as! ProductOptionsTVC
        cell.backgroundColor = .clear
        cell.lblHeader.text = listData[section].productName ?? ""
        return cell

    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        if indexPath.row == 0 {
            let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsType") as! ProductOptionsTVC
            cell.lblProductProperties.text =  "# Color"
            return cell
            
        } else if indexPath.row == 1 {
            let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsColor") as! ProductOptionsTVC
            cell.lblColor.text = listData[indexPath.section].color?.first?.color ?? ""
            let color = UIColor(hexStringNew: listData[indexPath.section].color?.first?.colorCode ?? "")
            cell.colorView.backgroundColor = color
            return cell
        } else if indexPath.row == 2 {
            let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsType") as! ProductOptionsTVC
            cell.lblProductProperties.text =  "# Size"
            return cell
        } else if indexPath.row == 3{
            let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsSize") as! ProductOptionsTVC
            cell.lblSize.text = listData[indexPath.section].size?.first?.size ?? ""
            return cell
        } else if indexPath.row == 4{
            let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsType") as! ProductOptionsTVC
            cell.lblProductProperties.text = "# Amount"
            return cell
        }else {
            let cell = productTableView.dequeueReusableCell(withIdentifier: "OptionsSize") as! ProductOptionsTVC
            cell.lblSize.text = listData[indexPath.section].amount?.first?.amount ?? "0"
            return cell
        }
    }
}

//MARK: - API'S
extension ProductOptionsVC {
    private func getListApiCall(){
        productTableView.delegate  = self
        productTableView.dataSource = self
        listModel.optionProductList { data in
            self.listData = data?.product ?? []
            print(self.listData.count)
//            for i in self.listData {
//                self.color = i.color ?? [Color]()
//                self.size = i.size
//                self.totalCount = (self.size?.count ?? 0) + self.color.count
//            }
            self.productTableView.reloadData()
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



