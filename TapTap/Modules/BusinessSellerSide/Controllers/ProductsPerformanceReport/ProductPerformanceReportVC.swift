//
//  ProductPerformanceReportVC.swift
//  TapTap
//
//  Created by cql136 on 01/08/22.
//

import UIKit

class ProductPerformanceReportVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var collectioViewProduct: UICollectionView!
    @IBOutlet weak var productTableView: UITableView!
    @IBOutlet weak var sideMenu : UIButton!
    
    //MARK: - VARIABLES
    var arrayForColl = [NSLocalizedString("Top Performers Products", comment: ""),NSLocalizedString("Most Refunded Product Report", comment: ""),NSLocalizedString("Frequently Added Product", comment: "")]
    var countForCollection = Int()
    private var viewModel = FavProductViewModel()
    private var listData : [FavouriteProductModelBody]?
    private var getListViewModel = ProductPerformanceViewModel()
    private var getListData : ProductPerformanceModelBody?
  //private var getTopProduct : ProductPerformanceModelBody?
    private var collectionViewIndex = 0
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: UIButton) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
    
    //MARK: - FUNCTION
    func setup(){
        collectioViewProduct.delegate = self
        collectioViewProduct.dataSource = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        listApiCall()
        getListApiCall()
    }
}

//MARK: - COLLECTIONVIEW DELEGATE DATASOURCE
extension ProductPerformanceReportVC: UICollectionViewDelegate,UICollectionViewDataSource ,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrayForColl.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectioViewProduct.dequeueReusableCell(withReuseIdentifier: "ProductPerformanceReportCVC", for: indexPath) as! ProductPerformanceReportCVC
        cell.lbl.text = arrayForColl[indexPath.item]
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        return CGSize(width: 240 - 0, height: 35)
//    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionViewIndex = indexPath.row
        getListApiCall()
    }
}

//MARK: -  TABLEVIEW DELEGATE DATASOURCE
extension ProductPerformanceReportVC: UITableViewDelegate ,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if collectionViewIndex == 0 {
            return self.getListData?.topPerformance?.count ?? 0
        }
        else if collectionViewIndex == 1 {
            return self.getListData?.mostRefund?.count ?? 0
        }
        else {
            return self.getListData?.frequentlyAdded?.count ?? 0
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = productTableView.dequeueReusableCell(withIdentifier: "ProductPerformanceReportTVC") as! ProductPerformanceReportTVC

        if collectionViewIndex == 0 {
          let topPerformance = self.getListData?.topPerformance?[indexPath.row]
            //--- set data
            if let productName = topPerformance?.name {
                cell.lblProductName.text = productName
            }
            
            
            
            if let prouductImage = topPerformance?.image {
                cell.imgProduct.imageLoad2(imageUrl: prouductImage)
            }
            if let lblWish = topPerformance?.wishlistUserCount {
                cell.lblWish.text = "\(lblWish)"
            }
            if let productNumberLbl = topPerformance?.sku {
                cell.productNumberLbl.text = "\(productNumberLbl)"
            }
        }
        else if collectionViewIndex == 1 {
           let mostRefund = self.getListData?.mostRefund?[indexPath.row]
            //--- set data
            if let productName = mostRefund?.name {
                cell.lblProductName.text = productName
            }
            if let prouductImage = mostRefund?.image {
                cell.imgProduct.imageLoad2(imageUrl: prouductImage)
            }
            if let lblWish = mostRefund?.wishlistUserCount {
                cell.lblWish.text = "\(lblWish)"
            }
            if let productNumberLbl = mostRefund?.sku {
                cell.productNumberLbl.text = "\(productNumberLbl)"
            }
        }
        else {
            let frequentlyAdded = self.getListData?.frequentlyAdded?[indexPath.row]
            //--- set data
            if let productName = frequentlyAdded?.name {
                cell.lblProductName.text = productName
            }
            if let prouductImage = frequentlyAdded?.image {
                cell.imgProduct.imageLoad2(imageUrl: prouductImage)
            }
            if let lblWish = frequentlyAdded?.wishlistUserCount {
                cell.lblWish.text = "\(lblWish)"
            }
            if let productNumberLbl = frequentlyAdded?.sku {
                cell.productNumberLbl.text = "\(productNumberLbl)"
            }
        }
        return cell
    }
}

//MARK: - API'S
extension ProductPerformanceReportVC {
    private func listApiCall(){
        viewModel.getFavProductListApi { data in
            self.listData = data ?? [FavouriteProductModelBody]()
            self.productTableView.reloadData()
        }
    }
    private func getListApiCall(){
        productTableView.delegate = self
        productTableView.dataSource = self
        getListData?.frequentlyAdded?.removeAll()
        getListData?.mostRefund?.removeAll()
        getListData?.topPerformance?.removeAll()
        getListViewModel.getProdiuctPerformance { data in
            self.getListData = data
            self.collectioViewProduct.reloadData()
            self.productTableView.reloadData()
        }
    }
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            sideMenu.tintColor = .white
          } else {
              sideMenu.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              sideMenu.tintColor = .white
          } else {
              sideMenu.tintColor = .black
          }}}
