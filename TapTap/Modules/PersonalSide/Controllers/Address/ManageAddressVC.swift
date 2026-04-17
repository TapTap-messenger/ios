//
//  ManageAddressVC.swift
//  TapTap
//
//  Created by cql199 on 22/08/22.
//

import UIKit
import SkeletonView
class ManageAddressVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = AddAddressViewMidel()
    private var listData = [AddressListModelBody]()
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setup()
        setDarkModelayout()
    }
    
    //MARK: - FUCNTION
    private func setup(){
        getListApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: Any) {
//        self.navigationController?.popViewController(animated: false)
        showSellerMenu()
    }
    @IBAction func btnAddNewAddress(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(identifier: "AddNewAddressVC") as! AddNewAddressVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @objc func setDefaultBtn(_ sender: UIButton){
        if let id = self.listData[sender.tag].id ,let isDefault = self.listData[sender.tag].isDefault{
            if isDefault == 0 {
                self.viewModel.setDefaultAddress(id: id) {
                    self.getListApiCall()
                }
            }
        }
    }
    //MARK: - DARK MODE
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
          } else {
              btnSideMenu.tintColor = .black
          }
      }
      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              btnSideMenu.tintColor = .white
          } else {
              btnSideMenu.tintColor = .black
          }
      }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension ManageAddressVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 2
        }
        else {
            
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
            
            
            let title = listData[indexPath.row].isDefault == 1 ? "Default" : "Set Default"
            cell.btnDefault.setTitle(title, for: .normal)
            cell.btnDefault.tag = indexPath.row
            cell.btnDefault.addTarget(self, action: #selector(setDefaultBtn(_:)), for: .touchUpInside)
            //------ Set values
            if let name = listData[indexPath.row].firstname, let lastName =  listData[indexPath.row].lastname{
                cell.lblName.text = "\(name) \(lastName)"
            }
            if let address = listData[indexPath.row].address {
                cell.lblAddress.text = address
            }
            if let cardNumber = listData[indexPath.row].phone {
                cell.lblNumber.text = cardNumber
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
        
        
        
        
        return cell
    }

}

//MARK: - TABLEVIEW CELL
class ManageAddressTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblNumber: UILabel!
    
    @IBOutlet weak var btnDefault: UIButton!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var btnEdit: UIButton!
  
    
    //MARK: - VARIABLES
    var callBackDeleteAddress : (()->())?
    var callBackEdit : (() ->())?
    var callBackDefaultCard : (()->())?
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    //MARK: - ACTION
    @IBAction func btnDefaultAction(_ sender: UIButton){
        
        callBackDefaultCard?()
    }
    @IBAction func btnDeleteAction(_ sender: UIButton) {
        callBackDeleteAddress?()
    }
    @IBAction func btnEditAction(_ sender: UIButton) {
        callBackEdit?()
    }
}

//MARK: - API'S
extension ManageAddressVC {
    
    private func getListApiCall(){
        self.listData.removeAll()
        viewModel.getAddressApi { data in
            self.isAnimation = false
            self.listData = data ?? [AddressListModelBody]()
            if self.listData.count == 0 {
                self.tblView.setNoDataMessage("No address added", txtColor: .white)
            }else {
                self.tblView.backgroundView = nil
            }
            self.tblView.reloadData()
        }
    }
    
    //editApi
    private func editApi(firstname:String,lastname:String,address:String,state:String,city:String,country:String,postalcode:String,phone:String,id:Int){
        viewModel.updateAddressApi(firstname: firstname, lastname: lastname, address: address, state: state, city: city, country: country, postalcode: postalcode, phone: phone, id: id) {

        }
    }
   
}
