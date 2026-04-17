//
//  ManageAddressFinalPaymentVC.swift
//  TapTap
//
//  Created by CQL on 06/11/23.
//

import UIKit
import SkeletonView

class ManageAddressFinalPaymentVC: UIViewController {

    //MARK: - OUTLETS
    @IBOutlet weak var tblView : UITableView!
    
    //MARK: - VARIABLES
    private var viewModel = AddAddressViewMidel()
    private var listData = [AddressListModelBody]()
    private var isAnimation = true
    var subprice = 0.0
    var addressID = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: setup
    private func setup(){
        tblView.delegate = self
        tblView.dataSource = self
    }
    
    //MARK: viewWillAppear
    override func viewWillAppear(_ animated: Bool) {
        self.getListApiCall()
    }
    
    //MARK:  addAdressBtnClick
    @IBAction func addAdressBtnClick(_ sender:Any){
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(identifier:"AddNewAddressVC") as! AddNewAddressVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    //MARK: ContineClick
    @IBAction func ContineClick(_ sender: Any) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(identifier:"PaymentMenthodVC") as! PaymentMenthodVC
        vc.subprice = self.subprice
        vc.addressID = self.addressID
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension ManageAddressFinalPaymentVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 1
        }
        else {
            if listData.count == 0 {}
            return listData.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ManageAddressTVC") as! ManageAddressTVC
        
        if isAnimation {
            cell.lblName.showAnimatedGradientSkeleton()
            cell.lblNumber.showAnimatedGradientSkeleton()
            cell.lblAddress.showAnimatedGradientSkeleton()
            cell.btnEdit.showAnimatedGradientSkeleton()
            cell.btnDelete.showAnimatedGradientSkeleton()
            cell.btnDefault.showAnimatedGradientSkeleton()
        }
        else {
            cell.lblName.hideSkeleton()
            cell.lblNumber.hideSkeleton()
            cell.lblAddress.hideSkeleton()
            cell.btnEdit.hideSkeleton()
            cell.btnDelete.hideSkeleton()
            cell.btnDefault.hideSkeleton()
            
            //------ Set values
            if let name = listData[indexPath.row].firstname {
                cell.lblName.text = name
            }
            if let address = listData[indexPath.row].address {
                cell.lblAddress.text = address
            }
            if let cardNumber = listData[indexPath.row].phone {
                cell.lblNumber.text = cardNumber
            }
            if let isDefault = listData[indexPath.row].isDefault {
                if isDefault == 1 {
                    addressID = listData[indexPath.row].id ?? 0
                    cell.btnDefault.setTitle("Default", for: .normal)
                }
                else {
                    cell.btnDefault.setTitle("Set default", for: .normal)
                }
            }
        }

        //------------
        
        //Delete api
        cell.callBackDeleteAddress = {
            let alert = UIAlertController(title: "Delete address", message: "Are you sure want to delete address?", preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
                self.viewModel.deleteAddress(id: self.listData[indexPath.row].id ?? 0) {
                    self.getListApiCall()
                }
            })
            alert.addAction(ok)
            let cancel = UIAlertAction(title: "Cancel", style: .default, handler: { action in self.dismiss(animated: true, completion: nil)
            })
            alert.addAction(cancel)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
        
        //Edit api
        cell.callBackEdit = {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddNewAddressVC") as! AddNewAddressVC
            vc.isEdit = true
            vc.firstName = self.listData[indexPath.row].firstname ?? ""
            vc.lastName = self.listData[indexPath.row].lastname ?? ""
            vc.country = self.listData[indexPath.row].country ?? ""
            vc.zipCode = self.listData[indexPath.row].postalcode ?? ""
            vc.city = self.listData[indexPath.row].city ?? ""
            vc.address = self.listData[indexPath.row].address ?? ""
            vc.phoneNumber = self.listData[indexPath.row].phone ?? ""
            vc.state = self.listData[indexPath.row].state ?? ""
            vc.id = Int(self.listData[indexPath.row].id ?? 0)
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
        //default
        cell.callBackDefaultCard = {
          let id =  self.listData[indexPath.row].id
            self.setDefaultApiCall(ID: id ?? 0)
        }
        return cell
    }
    private func getListApiCall(){
        self.listData.removeAll()
        viewModel.getAddressApi { data in
            self.isAnimation = false
            self.listData = data ?? [AddressListModelBody]()
            self.tblView.reloadData()
        }
    }
    
    //editApi
    private func editApi(firstname:String,lastname:String,address:String,state:String,city:String,country:String,postalcode:String,phone:String,id:Int){
        viewModel.updateAddressApi(firstname: firstname, lastname: lastname, address: address, state: state, city: city, country: country, postalcode: postalcode, phone: phone, id: id) {

        }
    }
    
    //Set default
    func setDefaultApiCall(ID:Int){
        viewModel.setDefaultAddress(id: ID) {
            self.getListApiCall()
        }
    }
}

