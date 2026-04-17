//
//  RequestsVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit
import SkeletonView

class RequestsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var RequestsTableView: UITableView!
    @IBOutlet weak var backLogo: UIButton!
    @IBOutlet weak var noDataVw: UIView!
    @IBOutlet weak var btnAddNewCat : UIButton!
    //MARK: - VARIABLES
    private var viewModel = AddAddressViewMidel()
    private var listData = [CategoryRequestListModelBody]()
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setDarkModelayout()
        setup()
        getListApiCall()
    }
   
    
    //MARK: - ACTION
    @IBAction func btnAddCategoryRequest(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "RequestNewCategoryPopUpVC") as! RequestNewCategoryPopUpVC
        vc.modalPresentationStyle = .overFullScreen
        vc.callBack = {
            self.getListApiCall()
        }
        self.navigationController?.present(vc, animated: true, completion: nil)
    }
    @IBAction func btnSideMenu(_ sender: Any) {
        //        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
    
    //MARK: - FUNCTION
    func setup() {
        RequestsTableView.delegate = self
        RequestsTableView.dataSource = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
}

//MARK: - TABLEVIEW DELEGAET DATASOURCE
extension RequestsVC : UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 1
        }
        else {
            return listData.count
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = RequestsTableView.dequeueReusableCell(withIdentifier: "RequestsTVC") as! RequestsTVC
        
        //Set animation
        if isAnimation {
            cell.lblCatName.showAnimatedGradientSkeleton()
            cell.lblProductCat.showAnimatedGradientSkeleton()
        }
        else {
            cell.lblCatName.hideSkeleton()
            cell.lblProductCat.hideSkeleton()
            
            //Set data
            if let catName = listData[indexPath.row].category?.name {
                cell.lblCatName.text = "\(NSLocalizedString("Category Name:", comment: ""))  \(catName)"
            }
            if let productName = listData[indexPath.row].name {
                cell.lblProductCat.text = "\(NSLocalizedString("Product Category:", comment: ""))  \(productName)"
            }
        }
        return cell
    }
}

//MARK: - API'S
extension RequestsVC{
    private func getListApiCall(){
        viewModel.categoryrequestListApi { data in
            self.isAnimation = false
            self.listData = data ?? [CategoryRequestListModelBody]()
            self.noDataVw.isHidden = data?.count == 0 ? false : true
            self.btnAddNewCat.isHidden = data?.count == 0 ? true : false
            self.RequestsTableView.reloadData()
        }
    }
    //Set dark mode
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
    }}
