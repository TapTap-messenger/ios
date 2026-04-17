//
//  SelectCatVC.swift
//  TapTap
//
//  Created by cql199 on 08/08/22.
//

import UIKit
import SkeletonView
class SelectCatVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productListingCV: UICollectionView!
    @IBOutlet weak var selectTypeCV: UICollectionView!
    @IBOutlet weak var btnContinue: UIButton!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = UserSelectCategoryModel()
    private var dataList = [SelectedCategory]()
    var arraryNames = ["Cql Cat","Liquid","Kid clothes","electronic"]
    private var postData : [String] = []
    var indexx : Int?
    var item = [SelectedItem]()
    struct SelectedItem {
        var selectedIndex = 0
        var isSelected = false
    }
    var updatetCat = String()
    var updateCatarrary = [Int]()
    var listData = SelectCatListBody()
    private var selectNames = [String]()
    private var totalNames = [String]()
    var matchingValues: [String] = []
    private var isAnimation = true
    var isMenuBtn = false
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        getSelectCat()
        listApiCall()
        getSelectCat()
    }
    
    //MARK: - ACTION
    @IBAction func btnContinue(_ sender: Any) {
        if postData.count < 3 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.minimumThreeCat.rawValue, comment: ""))
        }
        else {
            listUpdate()
        }
    }
    
    @IBAction func btnSideMenuAction(_ sender: UIButton) {
        showSellerMenu()
    }
    //MARK: - FUNCTION
    func setup(){
        if isMenuBtn {
            btnSideMenu.isHidden = false
        }
        else {
            btnSideMenu.isHidden = true
        }
        item.append(SelectedItem(selectedIndex: 0, isSelected: false))
        item.append(SelectedItem(selectedIndex: 1, isSelected: false))
        item.append(SelectedItem(selectedIndex: 2, isSelected: false))
        productListingCV.delegate = self
        productListingCV.dataSource = self
        selectTypeCV.delegate = self
        selectTypeCV.dataSource = self
    }
}

//MARK: - EXTENSION COLLECTIONVIEW DELEGATE DATASOURCE
extension SelectCatVC : UICollectionViewDelegate ,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isAnimation {
            return 3
        }
        else {
            if collectionView == selectTypeCV {
                return arraryNames.count
            }
            else {
                return dataList.count
            }
        }
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == productListingCV {
            let cell = productListingCV.dequeueReusableCell(withReuseIdentifier: "CategoriesListingCVC", for: indexPath) as! CategoriesListingCVC
            
            //set animation
            if isAnimation {
                cell.productImg.showAnimatedGradientSkeleton()
                cell.selectedImg.showAnimatedGradientSkeleton()
            }
            else {
                
                cell.selectedImg.hideSkeleton()
                cell.productImg.hideSkeleton()
                
                //Set images
                if let images = dataList[indexPath.row].image {
                    cell.productImg.imageLoad2(imageUrl: images)
                }
                
                print(matchingValues)
                
                //selected Check
                let selectedItems = dataList[indexPath.row].name ?? ""
                if postData.contains(selectedItems)
                {
                    cell.selectedImg.image = UIImage(named: "checked (2)")
                    let id = dataList[indexPath.row].id ?? 0
                    self.updateCatarrary.append(id)
                    self.updatetCat =  self.updateCatarrary.map { String($0) }.joined(separator: ",")
                }
                else {
                    cell.selectedImg.image = UIImage(named: "Ellipse 162")
                }
                print(updateCatarrary)
            }
                    return cell
        }
        else
        {
            let cell = selectTypeCV.dequeueReusableCell(withReuseIdentifier: "selectCategoriesCVC", for: indexPath) as! selectCategoriesCVC
            cell.lblName.text = arraryNames[indexPath.item]
            
            if indexPath.row == indexx {
                cell.lblName.textColor = .black
            }
            else
            {
                cell.lblName.textColor = .gray
            }
            return cell
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let coll = productListingCV.bounds.width
        return CGSize(width: coll/3-8, height: 120)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        if collectionView == selectTypeCV {
//            self.indexx = indexPath.row
//            self.selectTypeCV.reloadData()
//        }
//        else {
//            self.updateCatarrary.removeAll()
//            let selectedItems = dataList[indexPath.row].name
//            if let index1 = postData.firstIndex(of: selectedItems ?? "") {
//                postData.remove(at: index1)
//            }
//            else {
//                postData.append(selectedItems ?? "")
//            }
//            self.productListingCV.reloadData()
//        }
        self.updateCatarrary.removeAll()
        let selectedItems = dataList[indexPath.row].name
        if let index1 = postData.firstIndex(of: selectedItems ?? "") {
            postData.remove(at: index1)
        }
        else {
            postData.append(selectedItems ?? "")
        }
        self.productListingCV.reloadData()
    }
}

//MARK: - API 'S
extension SelectCatVC {
    private func listApiCall(){
        viewModel.selectCategoryApi(categoryId: "") { data in
            self.isAnimation = false
            self.dataList = data ?? []
            if let myIds = data {
                for i  in myIds {
                    if let id = i.name {
                        self.totalNames.append(id)
                    }
                }
            }
            print(self.totalNames)
            self.productListingCV.reloadData()
        }
    }
    private func listUpdate(){
        viewModel.updateCategoryApi(categoryId: self.updatetCat) {
//            self.rootPush(Index: 1, explorePopupValue: false)
            Store.autoLogin = true
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
            redViewController.selectedIndex = 1
            explorePopup = false
            let nav = UINavigationController.init(rootViewController: redViewController)
            nav.isNavigationBarHidden = true
            UIApplication.shared.windows.first?.rootViewController = nav
        }
    }
    private func getSelectCat(){
        viewModel.checkSeletCat { data in
            self.listData = data ?? SelectCatListBody()
            
            if let myData = self.listData.selected {
                for i in myData {
                    self.selectNames.append(i.name ?? "")
                    self.postData.append(i.name ?? "")
                }
            }
            for item in self.selectNames {
                if self.totalNames.contains(item) {
                    self.postData.append(item)
                }
            }
            self.productListingCV.reloadData()
            print(self.postData)
        }
    }
//    func setDarkModelayout(){
//          if traitCollection.userInterfaceStyle == .dark {
//            btnFiltter.tintColor = .white
//          } else {
//              btnFiltter.tintColor = .black
//          }
//      }
//      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
//          super.traitCollectionDidChange(previousTraitCollection)
//          if traitCollection.userInterfaceStyle == .dark {
//              btnFiltter.tintColor = .white
//          } else {
//              btnFiltter.tintColor = .black
//          }
//      }
}
