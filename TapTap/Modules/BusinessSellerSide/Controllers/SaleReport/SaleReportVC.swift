//
//  SaleReportVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class SaleReportVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var saleTableView: UITableView!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK:- VARIABELS
    private var viewModel = GetReportViewModel()
    var listData : [SalesReportBody]?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        getList()
        setDarkModelayout()
      
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: Any) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
}

//MARK: - TABLEVIEW DELEGATE,DATASOURCE
extension SaleReportVC: UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.listData?.count ?? 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = saleTableView.dequeueReusableCell(withIdentifier: "SaleReportTVC") as! SaleReportTVC
    
        return cell
    }
}

//MARK: - API'S
extension SaleReportVC {
    private func getList (){
        saleTableView.delegate = self
        saleTableView.dataSource = self
        viewModel.getSalesReportApi { resp in
            self.listData = resp
            if resp?.count == 0 {
                self.saleTableView.setNoDataMessage("No sales report found", txtColor: .white)
            }else {
                self.saleTableView.backgroundView = nil
            }
            self.saleTableView.reloadData()
        }
    }
    
    
    //Set dark mode and light mode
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
