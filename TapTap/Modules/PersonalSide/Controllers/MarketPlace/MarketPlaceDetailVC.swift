//
//  MarketPlaceDetailVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit

class MarketPlaceDetailVC: UIViewController {
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var collVw : UICollectionView!
    @IBOutlet weak var tblHeight :  NSLayoutConstraint!
    @IBOutlet weak var categoryNameLbl : UILabel!
    @IBOutlet weak var categoryImgVw : UIImageView!
    var catId : Int?
    var catImage : String?
    var catName : String?
    var subCatId : Int?
    var isLoading = false
    lazy var viewModel = ProductDetailsOrListViewModel()
    lazy var favVM = FavProductViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpTableColl()
        TranslationService.shared.translateText( textToTranslate: catName ?? "", completion: { txt, error in
             if error == nil {
                 DispatchQueue.main.async {
                     self.categoryNameLbl.text = txt
                 }
             } else {
                 DispatchQueue.main.async {
                     self.categoryNameLbl.text = self.catName ?? ""
                 }
             }
        })
        
       
        categoryImgVw.LoadImage(baseUrl: "", imageUrl: catImage ?? "")
        setUpCatListing()
    }
    
    func setUpCatListing(){
        if let catId = self.catId {
            viewModel.getSubCatListAPI(type: 0, categoryId: catId, subcategoryId: 0,pageNumber: 0,totalItemPerPage: 0) {
                if self.viewModel.CategoryBody?.count ?? 0 > 0 {
                    self.subCatId = self.viewModel.CategoryBody?.first?.id ?? 0
                    self.getSubCatProductList(subCatId: self.subCatId ?? 0,showLoader: true,isLoading: false)
                }
                self.collVw.reloadData()
            }
        }
    }
    
    
    func getSubCatProductList(subCatId:Int,showLoader:Bool,isLoading:Bool){
        viewModel.getSubCatListAPI(type: 1, categoryId: 0, subcategoryId: subCatId,showLoader: showLoader,pageNumber: self.viewModel.SubCatCurrentPage,totalItemPerPage: 10,isLoading: isLoading) {
            guard self.viewModel.SubCatCurrentPage <= self.viewModel.SubCatTotalPages else {
                self.viewModel.SubCatBody?.removeAll()
                self.tblVw.reloadData()
                return
            }
            self.isLoading = true
            self.tblVw.reloadData()
            self.isLoading = false
        }
    }
    
    func setUpTableColl(){
        tblVw.delegate = self
        tblVw.dataSource = self
        collVw.delegate = self
        collVw.dataSource = self
        self.collVw.register(UINib(nibName: "AllCategoryCVC", bundle: nil), forCellWithReuseIdentifier: "AllCategoryCVC")
        self.tblVw.register(UINib(nibName: "AllCategoryTVC", bundle: nil), forCellReuseIdentifier: "AllCategoryTVC")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        tblVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        tblVw.removeObserver(self, forKeyPath: "contentSize")
    }
    
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            if(keyPath == "contentSize"){
                if let newvalue = change?[.newKey]
                {
                    let newsize  = newvalue as! CGSize
                    tblHeight.constant = newsize.height
                }
            }
        }
    
    @IBAction func backBtn (_ sender : UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func btnAddToFav(_ sender : UIButton){
        print("btnAddToFav")
        if let productId = viewModel.SubCatBody?[sender.tag].id,let isFav = viewModel.SubCatBody?[sender.tag].isFav {
            favVM.addToFavApi(productId: productId) {
                let point = sender.convert(CGPoint.zero, to: self.tblVw)
                if let indexPath = self.tblVw.indexPathForRow(at: point) {
                    let cell = self.tblVw.cellForRow(at: indexPath) as! AllCategoryTVC
                    self.viewModel.SubCatBody?[sender.tag].isFav = isFav == 1 ? 0 : 1
                    cell.favBtn.isSelected = self.viewModel.SubCatBody?[sender.tag].isFav == 1 ? true : false
                }
            }
        }
    }
    
}
extension MarketPlaceDetailVC :  UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.SubCatBody?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "AllCategoryTVC" ) as? AllCategoryTVC else {
            return UITableViewCell()
        }
        cell.favBtn.tag = indexPath.row
        cell.favBtn.addTarget(self, action: #selector(btnAddToFav(_:)), for: .touchUpInside)
        cell.listing = viewModel.SubCatBody?[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "ProductDetailsVC") as? ProductDetailsVC else { return }
        vc.productId = viewModel.SubCatBody?[indexPath.row].id ?? 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
extension MarketPlaceDetailVC :  UICollectionViewDelegate , UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if viewModel.CategoryBody?.count == 0 {
            collectionView.setNoDataMessage("No subcategory found", txtColor: .white)
        }else {
            collectionView.backgroundView = nil
        }
        return viewModel.CategoryBody?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "AllCategoryCVC", for: indexPath ) as? AllCategoryCVC else {
            return UICollectionViewCell()
        }
        cell.listing =  viewModel.CategoryBody?[indexPath.item]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.subCatId = self.viewModel.CategoryBody?[indexPath.item].id ?? 0
        self.getSubCatProductList(subCatId: self.viewModel.CategoryBody?[indexPath.item].id ?? 0,showLoader: true,isLoading: false)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let square = (collectionView.frame.size.width / 5.5) - 10
        return CGSize(width: square, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
}
extension MarketPlaceDetailVC: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let tableViewHeight = scrollView.frame.size.height
        
        if offsetY + tableViewHeight >= contentHeight {
              if !isLoading && self.viewModel.SubCatCurrentPage < self.viewModel.SubCatTotalPages {
                  self.isLoading = true
                  self.viewModel.SubCatCurrentPage += 1
                  if self.viewModel.CategoryBody?.count ?? 0 > 0 {
                      self.getSubCatProductList(subCatId: self.subCatId ?? 0,showLoader: false,isLoading: true)
                  }
              }
          }
    }
}
