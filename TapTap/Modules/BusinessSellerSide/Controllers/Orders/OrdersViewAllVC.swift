//
//  OrdersViewAllVC.swift
//  TapTap
//
//  Created by cqlm2 on 10/01/24.
//

import UIKit

class OrdersViewAllVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    var modelBody : [OrderListingModelBody]?
    lazy var viewModel = OrderListingViewModel()
    private var isLoading = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblVw.delegate = self
        tblVw.dataSource = self
        viewModel.orderCurrentPage = 1
        viewModel.orderTotalPages = 1
        setUpData(showLoader: true, isloading: false)
    }
    
    func setUpData(showLoader:Bool,isloading:Bool){
        viewModel.orderListingApi(dateFrom: 0, dateTo: 0,showLoader: showLoader,pageNumber: viewModel.orderCurrentPage,totalItemPerPage: 15,isLoading: isloading) { resp in
            if let resp = resp {
                if isloading == false {
                    self.modelBody = resp
                }else {
                    self.modelBody?.append(contentsOf: resp)
                }
            }
            
            if resp?.count == 0 {
                self.tblVw.setNoDataMessage("No order found", txtColor: .white)
            }else {
                self.tblVw.backgroundView = nil
            }
            self.isLoading = true
            self.tblVw.reloadData()
            self.isLoading = false
        }
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
extension OrdersViewAllVC : UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        self.modelBody?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblVw.dequeueReusableCell(withIdentifier: "OrdersViewAllTVC") as! OrdersViewAllTVC
        cell.listing = modelBody?[indexPath.row]
        return cell
    }
    
    
}
extension OrdersViewAllVC: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let collViewHeight = scrollView.frame.size.height
        if tblVw.isDragging {
            if offsetY + collViewHeight > contentHeight {
                if !isLoading && self.viewModel.orderCurrentPage <= self.viewModel.orderTotalPages {
                    self.isLoading = true // Set isLoading to true before making the API call
                    self.viewModel.orderCurrentPage += 1
                    self.setUpData(showLoader:false,isloading:true)
                }
            }
        }
    }
}
