//
//  ShippingProfileVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit
import SkeletonView

class ShippingProfileVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var shippingProfileTableView: UITableView!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = ShippingProfileViewModel()
    private var listData = [GetShippingProfileModelBody]()
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
       
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getListApiCall()
        setDarkModelayout()
    }
    //MARK:  - ACTION
    @IBAction func btnCreateProfile(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "CreateShippingProfileVC") as! CreateShippingProfileVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {
        showSellerMenu()
    }
    
}

//MARK:  -EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension ShippingProfileVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 3
        }
        else {
            return listData.count
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = shippingProfileTableView.dequeueReusableCell(withIdentifier: "ShippingProfileTVC") as! ShippingProfileTVC
        // tag
        cell.btnEdit.tag = indexPath.row
        cell.btnDelete.tag = indexPath.row
         
        //Set Animation
        if isAnimation {
            cell.lblState.showAnimatedGradientSkeleton()
            cell.lblCont.showAnimatedGradientSkeleton()
            cell.lblName.showAnimatedGradientSkeleton()
            cell.lblCountry.showAnimatedGradientSkeleton()
            cell.backView.showAnimatedGradientSkeleton()
            cell.btnEdit.showAnimatedGradientSkeleton()
            cell.btnDelete.showAnimatedGradientSkeleton()
        }
        else {
            cell.btnEdit.hideSkeleton()
            cell.btnDelete.hideSkeleton()
            cell.lblState.hideSkeleton()
            cell.lblCont.hideSkeleton()
            cell.lblName.hideSkeleton()
            cell.lblCountry.hideSkeleton()
            cell.backView.hideSkeleton()
            
            //Set data
            if let name = self.listData[indexPath.row].fname {
                cell.lblName.text = name
            }
            if let region = self.listData[indexPath.row].zone {
                cell.lblCont.text = region
            }
            if let countryName = self.listData[indexPath.row].country {
                cell.lblCountry.text = countryName
            }
            if let state = self.listData[indexPath.row].state {
                cell.lblState.text = state
            }
        }
        
        //Signing actions
        cell.btnDelete.addTarget(self, action: #selector(btndelete), for: .touchUpInside)
        cell.btnEdit.addTarget(self, action: #selector(btnedit), for: .touchUpInside)
        
        return cell
    }
    
    //btn action in tbl buttons
    @objc func btndelete(sender:UIButton){
        if let id = self.listData[sender.tag].id{
            CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this shipping profile?", comment: "")) { yessss in
                self.viewModel.deleteShippingProfileApi(id: id) {
                    self.getListApiCall()
                }
            } CancelMove: { nooo in
                print("No tapped")
            }
        }
        

        shippingProfileTableView.reloadData()
    }
    
    @objc func btnedit(sender: UIButton){
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "CreateShippingProfileVC") as! CreateShippingProfileVC
        vc.isFrom = .edit
        vc.editBody = self.listData[sender.tag]
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
}

//MARK: - API'S
extension ShippingProfileVC {
    private func getListApiCall(){
        shippingProfileTableView.delegate = self
        shippingProfileTableView.dataSource = self
        viewModel.getShippingProfileApi { data in
            self.isAnimation = false
            self.listData = data ?? [GetShippingProfileModelBody]()
            
            if data?.count == 0 {
                self.shippingProfileTableView.setNoDataMessage(NSLocalizedString("No Shipping Profile added yet",comment: ""), txtColor: .white)
            }else {
                self.shippingProfileTableView.backgroundView = nil
            }
            self.shippingProfileTableView.reloadData()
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
