//
//  ProductListPersonalVC.swift
//  TapTap
//
//  Created by cql199 on 18/08/22.
//

import DropDown
import UIKit
struct EscrowDaysModel {
    var fullString : String?
    var daysNo : Int?
}
class ProductListPersonalVC: UIViewController {
    //MARK: - OUTLETS
    @IBOutlet weak var productTableVew: UITableView!
    
    //MARK: - VARIABLES
    private var viewModel = OrderListingViewModel()
    private var listData : [OrderListingModelBody]?
    private var orderItems : [OrderItem]?
    var escrowBody = [EscrowDaysModel]()
    var orderId : Int?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - FUNCTION
    private func setup() {
        self.listApiCall()
        self.getEscrowApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnPopAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func btnReturnOrder(_ sender: UIButton){
       
        let row = sender.tag
        let stry = UIStoryboard(name: "Main", bundle: nil)
        let vc = stry.instantiateViewController(withIdentifier: "ReasonForReturnVC") as! ReasonForReturnVC
        vc.modalPresentationStyle = .overCurrentContext
        vc.isFromCancel = self.orderItems?[row].orderStatus == 2 ? false : true
        vc.callBack = { txt in
            
            if let orderId = self.orderItems?[row].orderID, let productID =  self.orderItems?[row].productID,let newAmount = self.orderItems?[row].netAmount  {
                
                if self.orderItems?[row].orderStatus == 2 {
                    self.viewModel.returnorderAPI(orderId: orderId, productId: productID, reason: txt,netAmount: newAmount) {
                        self.listApiCall()
                    }
                } else if self.orderItems?[row].orderStatus == 1 || self.orderItems?[row].orderStatus == 0{
                    self.viewModel.cancelOrderAPI(orderId: self.orderItems?[row].orderID ?? 0, productId: productID, reason: txt, netAmount: newAmount) {
                        self.listApiCall()
                    }
                }
            }
        }
       
        self.navigationController?.present(vc, animated: true)
        
    }
    
    @objc func btnReceivedOrder(_ sender: UIButton){
        
        let row = sender.tag
        
        print(self.orderItems?[row] as Any)
        if self.orderItems?[row].isReceived == 0 {
            if let id =  self.orderItems?[row].id {
                viewModel.updateReceivedStatusAPI(id: id, isReceived: 1) {
                    self.listApiCall()
                }
            }
        } else if self.orderItems?[row].isReceived == 1 && self.orderItems?[row].isRated == 0{
            print("product is received")
            if let  productID =  self.orderItems?[row].id{
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                let vc = stry.instantiateViewController(withIdentifier: "RateReviewPopupVC") as! RateReviewPopupVC
                vc.modalPresentationStyle = .overCurrentContext
                vc.ratingCallBack  = { rating, review in
                    print(rating,review)
                    self.viewModel.addProductReviewAPI(productId: productID, review: review, rating: rating) {
                        CommonUtilities.shared.showAlert(message: NSLocalizedString("Product rating & review added", comment: ""))
                        self.navigationController?.popViewController(animated: true)
                    }
                }
                self.present(vc, animated: true)
            }
            
        }
    }
    
    
    @objc func btnEscrowTime(_ sender: UIButton){
        
        let row = sender.tag
        if let orderItemId =  self.orderItems?[row].id{
            let dropDown =  DropDown()
            dropDown.dataSource = self.escrowBody.map({$0.fullString ?? ""})
            dropDown.anchorView = sender
            dropDown.bottomOffset = CGPoint(x: 0, y: (sender as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                print(item)
                self?.viewModel.updateEscrowTiming(orderItemId: orderItemId, escrowTime: self?.escrowBody[index].daysNo ?? 0) {
                    self?.listApiCall()
                }
            }
        }
    }
}

//MARK: - UITABLEVIEW DELEGATE DATASOURCE
extension ProductListPersonalVC: UITableViewDelegate,UITableViewDataSource {
    
//    func numberOfSections(in tableView: UITableView) -> Int {
//        return orderItems?.count ?? 0
//    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orderItems?.count ?? 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = productTableVew.dequeueReusableCell(withIdentifier: "ProductListPersonalTVC") as! ProductListPersonalTVC
        
        //set data ----------------------
        if let productImage = self.orderItems?[indexPath.row].productImage{
            cell.imageProduct.imageLoad2(imageUrl: productImage)
        }
        if let productName =  self.orderItems?[indexPath.row].productName {
            self.translateText(text: productName, lable: cell.lblProductName)
          //  cell.lblProductName.text = "\(productName)"
        }
        if let brandName = self.orderItems?[indexPath.row].brandName {
            self.translateText(text: "Brand Name: \(brandName)", lable: cell.lblBrandName)
            //cell.lblBrandName.text = "Brand Name: \(brandName)"
        }
        if let productPirce = self.orderItems?[indexPath.row].netAmount {
            self.translateText(text: "Price: $\(productPirce)", lable: cell.lblProductPrice)
           // cell.lblProductPrice.text = "Price: \(productPirce)"
        }
        
        if let productQty = self.orderItems?[indexPath.row].qty?.description {
            self.translateText(text: "Qty: \(productQty)", lable: cell.lblProductQty)
           // cell.lblProductQty.text = "Qty: \(productQty)"
        }
        
        if let productType = self.orderItems?[indexPath.row].productType {
            self.translateText(text: "ProductType: \(productType == 1 ?  "Physical" : "Electronic" )", lable: cell.lblProductType)
            //cell.lblProductType.text = "ProductType: \(productType == 1 ?  "Physical" : "Electronic" )"
        }
        
        
        if let statusType = self.orderItems?[indexPath.row].orderStatus ,let isCancelled = self.orderItems?[indexPath.row].isCancel{
            cell.statusVw.backgroundColor = statusType == 0 ? .orange : statusType == 1 ? .orange : AppColors.green.value
            if selectType == "seller" {
                let escrowTime = self.orderItems?[indexPath.row].escrowTime ?? 0
                cell.btnEscrowTime.isUserInteractionEnabled = false
                self.translateButtonText(text: (escrowTime == 0 ? "" : "Extended Escrow Time by: \(escrowTime)days"), btn: cell.btnEscrowTime)
               // cell.btnEscrowTime.setTitle(escrowTime == 0 ? "" : "Extended Escrow Time by: \(escrowTime)days", for: .normal)
                cell.cancelVw.isHidden = true
                cell.btnStatus.isUserInteractionEnabled = false
                cell.statusVw.isHidden = statusType == 2 ? true : false
                self.translateText(text: (statusType == 0 ? "PENDING" : statusType == 1 ? "IN PROGRESS" : "COMPLETED"), lable: cell.statusLbl)
              //  cell.statusLbl.text = statusType == 0 ? "PENDING" : statusType == 1 ? "IN PROGRESS" : "COMPLETED"
            } else {
                cell.btnEscrowTime.isUserInteractionEnabled = true
                if statusType != 2 {
                    if statusType == 0 && isCancelled == 1{
                        cell.cancelVw.isHidden = false
                        translateText(text: "CANCEL", lable: cell.lblOption)
                       // cell.lblOption.text = "CANCEL"
                        cell.btnStatus.isUserInteractionEnabled = false
                        translateText(text: "PENDING", lable: cell.statusLbl)
                        //cell.statusLbl.text = "PENDING"
                        cell.btnEscrowTime.isHidden = true
                    } else if statusType == 1 && isCancelled == 1{
                        translateText(text: "IN PROGRESS", lable: cell.statusLbl)
                    //    cell.statusLbl.text = "IN PROGRESS"
                        cell.btnStatus.isUserInteractionEnabled = false
                        translateText(text: "CANCEL", lable: cell.lblOption)
                      //  cell.lblOption.text = "CANCEL"
                        cell.btnEscrowTime.isHidden = true
                        cell.cancelVw.isHidden = false
                    } else if statusType == 1 || statusType == 0 && isCancelled == 0{
                        cell.statusVw.isHidden  = true
                        cell.cancelVw.isHidden = true
                        cell.btnStatus.isUserInteractionEnabled = false
                        cell.btnEscrowTime.isHidden = true
//                        cell.statusLbl.text = "IN PROGRESS"
//                        cell.btnStatus.isUserInteractionEnabled = false
//                        cell.lblOption.text = "CANCEL"
//                        cell.btnEscrowTime.isHidden = true
//                        cell.cancelVw.isHidden = false
                    }
                } else {
                    if self.orderItems?[indexPath.row].isReceived == 0 {
                        translateText(text: "RECEIVED", lable: cell.statusLbl)
                       // cell.statusLbl.text = "RECEIVED"
                        cell.cancelVw.isHidden = false
                        //cell.lblOption.text = "RETURN"
                        translateText(text: "RETURN", lable: cell.lblOption)
                        cell.btnStatus.isUserInteractionEnabled = true
                        if self.orderItems?[indexPath.row].escrowTime == 0 {
                            cell.btnEscrowTime.isHidden = false
                        } else {
                            cell.btnEscrowTime.isHidden = true
                        }
                        
                            
                    } else if self.orderItems?[indexPath.row].isReceived == 1 &&  self.orderItems?[indexPath.row].isRated == 0{
                        translateText(text: "ADD REVIEW", lable: cell.statusLbl)
                        //cell.statusLbl.text = "ADD REVIEW"
                        cell.btnStatus.isUserInteractionEnabled = true
                        cell.btnEscrowTime.isHidden = true
                        cell.statusVw.backgroundColor = AppColors.green.value
                        cell.cancelVw.isHidden = true
                       
                    } else if self.orderItems?[indexPath.row].isReceived == 1 &&  self.orderItems?[indexPath.row].isRated == 1 {
                        cell.cancelVw.isHidden = true
                        cell.btnEscrowTime.isHidden = true
                        cell.statusVw.isHidden = true
                    }
                }
            }
        }
        
     
        cell.btnStatus.tag = indexPath.row
        cell.btnCancel.tag = indexPath.row
        cell.btnEscrowTime.tag = indexPath.row
        cell.btnStatus.addTarget(self, action: #selector(btnReceivedOrder(_:)), for: .touchUpInside)
        cell.btnEscrowTime.addTarget(self, action: #selector(btnEscrowTime(_:)), for: .touchUpInside)
        cell.btnCancel.addTarget(self, action: #selector(btnReturnOrder(_:)), for: .touchUpInside)
        
        return cell
    }
}

//MARK: - API'S
extension ProductListPersonalVC {
    private func listApiCall() {
        
        productTableVew.delegate = self
        productTableVew.dataSource = self
        if let orderId = self.orderId {
            viewModel.orderListByIdApi(id: orderId) { resp in
                self.orderItems = resp?.orderItems ?? []
                if resp?.orderItems?.count ?? 0 == 0 {
                    self.productTableVew.setNoDataMessage("No order found", txtColor: .white)
                } else {
                    self.productTableVew.backgroundView = nil
                }
                self.productTableVew.reloadData()
            }
        }else {
            self.navigationController?.popViewController(animated: true)
        }
    
    }
    
    
    
    
    
private func getEscrowApiCall(){
        viewModel.getEscrowTiming { resp in
            for i in 0..<(resp?.count ?? 0){
                let obj = EscrowDaysModel(fullString: "Extent escrow time by \(resp?[i].days ?? 0) days",daysNo: (resp?[i].days ?? 0))
                self.escrowBody.append(obj)
            }
            print("---------",self.escrowBody)
        }
    }
}
extension ProductListPersonalVC {
    private func translateText(text: String,lable: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    lable.text = translatedText
                } else {
                    lable.text = text
                }
            }
        }
    }
    private func translateButtonText(text: String,btn: UIButton){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    btn.setTitle(translatedText, for: .normal)
                } else {
                    btn.setTitle(text, for: .normal)
                }
            }
        }
    }
    
}
