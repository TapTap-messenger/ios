//
//  TabShopBasketVC.swift
//  TapTap
//
//  Created by cql136 on 03/08/22.
//

import UIKit

class TabShopBasketVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblTaxCharges: UILabel!
    @IBOutlet weak var basketTableView: UITableView!
    @IBOutlet weak var lblShippingCharges: UILabel!
    @IBOutlet weak var lblCountItems: UILabel!
    @IBOutlet weak var lblSubTotal: UILabel!
    @IBOutlet weak var messagelbl: UILabel!
    
    //MARK: - VARIABLES

    private var viewModel = CartItemsViewModel()
    private var dataList = CartListingModelBody()
    private var countryName = String()
    var subPrice = 0.0
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.messagelbl.isHidden = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        let locale = Locale.current
        if let country = locale.regionCode, let countryName = locale.localizedString(forRegionCode: country) {
            print("Country Code: \(country)")
            print("Country Name: \(countryName)")
            self.countryName = countryName
        } else {
            print("Unable to determine country name.")
        }
        listApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnCheckOut(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name:"PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier:"ManageAddressFinalPaymentVC") as! ManageAddressFinalPaymentVC
        vc.subprice = self.subPrice
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: - TABLEVIEW DELEGATE DATASOURCE
extension TabShopBasketVC: UITableViewDelegate , UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataList.cart?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = basketTableView.dequeueReusableCell(withIdentifier: "TabShopBasketTVC") as! TabShopBasketTVC
        
        //set data ------
        let myData = dataList.cart?[indexPath.row].product
        if let productName = myData?.name {
            translateText(text: productName, label: cell.productNameLbl)
        }
        if let productPrice = myData?.netamount {
            cell.productPriceLbl.text = "$ \(productPrice)"
        }
        if let productImage = myData?.image {
            cell.productImg.imageLoad2(imageUrl: productImage)
        }
        cell.lblCount.text =  dataList.cart?[indexPath.row].qty?.description ?? "0"
        //Btn tags
        //------------
        cell.btnDelete.tag = indexPath.row
        cell.btnSub.tag = indexPath.row
        cell.btnAdd.tag = indexPath.row

        cell.btnDelete.addTarget(self, action: #selector(btnDeleteAction), for: .touchUpInside)
        cell.btnSub.addTarget(self, action: #selector(btnsub), for: .touchUpInside)
        cell.btnAdd.addTarget(self, action: #selector(btnadd), for: .touchUpInside)
        return cell
    }
    
    //Actions cell btn
    @objc func btnsub(sender:UIButton){
        
        if let myData = dataList.cart?[sender.tag], let myDataId = myData.id,let productCount = myData.qty {
            if productCount != 1 {
                viewModel.updateCartItemApi( qty: productCount - 1, id: myDataId) {
                    self.listApiCall()
                }
            }
        }
    }
    
    @objc func btnadd(sender: UIButton){
        if let myData = dataList.cart?[sender.tag], let myDataId = myData.id,let productCount = myData.qty {
            viewModel.updateCartItemApi( qty: productCount + 1, id: myDataId) {
                self.listApiCall()
            }
        }
    }
    @objc func btnDeleteAction(sender: UIButton){
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this order?", comment: "")) { yesTap in
            if let deleteID = self.dataList.cart?[sender.tag].id{
                self.deleteApiCall(ID: deleteID)
            }
        } CancelMove: { noTap in
            
        }
    }
}

//MARK: - API'S
extension TabShopBasketVC {
    
    //List api
    private func listApiCall(){
        
        basketTableView.delegate = self
        basketTableView.dataSource = self
        viewModel.cartListingApi { data in
            self.dataList = data ?? CartListingModelBody()
            self.lblTaxCharges.text  = String(data?.totalTaxCharges ?? 0)
            self.lblShippingCharges.text = String(data?.shippingCharges ?? 0)
            self.translateText(text: "Subtotal(\(data?.itemCount ?? 0) items):", label: self.lblCountItems)
            self.lblSubTotal.text = "\(data?.subTotal ?? 0)"
            self.subPrice = data?.subTotal ?? 0
            let total = data?.subTotal ?? 0
            if total > 0{
                self.messagelbl.isHidden = true
                self.basketTableView.isHidden = false
            }else{
                self.messagelbl.isHidden = false
                self.basketTableView.isHidden = true
            }
            self.basketTableView.reloadData()
        }
    }
    
    //delete api cart
    private func deleteApiCall(ID:Int){
        viewModel.deleteCartItemApi(id: ID) {
            self.listApiCall()
        }
    }
    
    private func translateText(text: String,label: UILabel){
        TranslationService.shared.translateText(textToTranslate: text, completion: { translatedTxt, error in
            DispatchQueue.main.async {
                if error == nil {
                    label.text = translatedTxt
                } else {
                    label.text = text
                }
            }
        })
    }
}
