//
//  ShowProductsVC.swift
//  TapTap
//
//  Created by cql136 on 01/09/22.
//

import UIKit

class ShowProductsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var listTableView: UITableView!
    
    //MARK: - VARIABLES
    private var viewModel = OrderListingViewModel()
    private var listData =  [OrderListingModelBody]()
    
    //MARK: - VIEW LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - ACTION
    @IBAction func btnPop(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - FUNCTION
    func setup(){
        listApiCall()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)}}
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension ShowProductsVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = listTableView.dequeueReusableCell(withIdentifier: "ShowProductsTVC") as! ShowProductsTVC
        
        if selectType == "seller" {
            cell.btnReturn.isHidden = true
            cell.btnAddRating.isHidden = true
        }
        else {
            //            cell.btnReturn.isHidden = false
            //            cell.btnAddRating.isHidden = false
            //set data
            if let price = listData[indexPath.row].total{
                cell.lblPrice.text = "$ \(price)"
            }
//            if let productName = listData[indexPath.row].orderItems {
//                cell.lblProductName.text = productName[indexPath.row].productName
//            }
//            if let qty = listData[indexPath.row].netAmount {
//                cell.lblQty.text = qty
//            }
//            if let productType = listData[indexPath.row].orderItems {
//                cell.lblProductType.text = "\(productType[indexPath.row].productType ?? 0)"
//            }
//            if let deliveredDate = listData[indexPath.row].orderItems {
//                cell.lblDeliveredBy.text =  "Delivered by:\(deliveredDate[indexPath.row].days ?? 0)"
//            }
//            if let productImage = listData[indexPath.row].orderItems {
//                cell.img.imageLoad2(imageUrl: productImage[indexPath.row].productImage ?? "")
//            }
        }
        
        //Set action
        cell.btnAddRating.tag = indexPath.row
        cell.btnReturn.tag = indexPath.row
        cell.btnAddRating.addTarget(self, action: #selector(btnAddrating), for: .touchUpInside)
        cell.btnReturn.addTarget(self, action: #selector(btnreturn), for: .touchUpInside)
        return cell
    }
    
    @objc func btnAddrating(sender:UIButton){
        let vc =  storyboard?.instantiateViewController(withIdentifier: "AddRatePopupVC") as! AddRatePopupVC
        vc.modalPresentationStyle = .overFullScreen
        self.navigationController?.present(vc, animated: false, completion: nil)
    }
    @objc func btnreturn(sender:UIButton){
        let vc =  storyboard?.instantiateViewController(withIdentifier: "ReasonForReturnVC") as! ReasonForReturnVC
        vc.modalPresentationStyle = .overFullScreen
        self.navigationController?.present(vc, animated: false, completion: nil)
    }
}

//MARK: - API'S
extension ShowProductsVC {
    private func listApiCall(){
        self.listData.removeAll()
        self.listTableView.delegate  = self
        self.listTableView.dataSource = self
//        viewModel.orderListingApi(dateFrom: 0, dateTo:0) { data in
//            self.listData = data ?? [OrderListingModelBody]()
//            print(self.listData.count)
//            if self.listData.count == 0 {
//                self.listTableView.setNoDataMessage("No order found", txtColor: .black)}
//            self.listTableView.reloadData()}
    }
}
