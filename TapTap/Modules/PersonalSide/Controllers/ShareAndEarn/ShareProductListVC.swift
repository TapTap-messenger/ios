//
//  ShareProductListVC.swift
//  TapTap
//
//  Created by cqlm2 on 18/12/23.
//

import UIKit
import SkeletonView

class ShareProductListVC: UIViewController {
    @IBOutlet weak var segmentCntrl: UISegmentedControl!
    @IBOutlet weak var tblVw : UITableView!
    @IBOutlet weak var backBtn : UIButton!
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var searchVw: UIView!
    var selectedType = 1
    var selectedCatId: Int?
    var catListBody: [SelectedCategory]?
    var listViewModel = GetProductListingViewModel()
    private var catVM : UserSelectCategoryModel? {
        return UserSelectCategoryModel()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        searchTF.delegate = self
        let img = self.accessibilityHint == "chat" ? UIImage(named: "backArrow") : UIImage(named: "Group 364")
        backBtn.setImage(img, for: .normal)
        tblVw.delegate = self
        collVw.delegate = self
        tblVw.dataSource = self
        collVw.dataSource = self
        tblVw.isSkeletonable = true
        collVw.isSkeletonable = true
        collVw.showAnimatedGradientSkeleton()
        self.collVw.register(UINib(nibName: "MarketPlaceCatCVC", bundle: nil), forCellWithReuseIdentifier: "MarketPlaceCatCVC")
        self.tblVw.register(UINib(nibName: "ShareEarnTVC", bundle: nil), forCellReuseIdentifier: "ShareEarnTVC")
        getCatListing()
        setDarkModelayout()
        segmentCntrl.apportionsSegmentWidthsByContent = true
    }
    
    
    @IBAction func segmentActionBtn(_ sender: UISegmentedControl) {
        self.selectedType = sender.selectedSegmentIndex + 1
        switch sender.selectedSegmentIndex {
        case 0: listApiCall(type: self.selectedType, categoryId: self.selectedCatId ?? 0)
        case 1: listApiCall(type: self.selectedType, categoryId: self.selectedCatId ?? 0)
        default:
            print(sender.selectedSegmentIndex)
        }
    }
    
    @IBAction func btnBack  (_ sender : UIButton) {
        if self.accessibilityHint == "chat"{
            self.navigationController?.popViewController(animated: true)
        } else {
            showSellerMenu()
        }
    }
    
    private func getCatListing() {
        self.catVM?.selectCategoryApi(categoryId: "", onsuccess: { [weak self] response in
            self?.catListBody = response
            if response?.isEmpty == false {
                self?.selectedCatId = response?.first?.id ?? 0
                self?.listApiCall(type: self?.selectedType ?? 1, categoryId: response?.first?.id ?? 0)
            }
            self?.collVw.hideSkeleton()
            self?.collVw.reloadData()
        })
    }
    
    private func listApiCall(type:Int,categoryId:Int) {
        self.listViewModel.productBody?.removeAll()
        self.tblVw.reloadData()
        listViewModel.shareEarnListingAPI(type: type,categoryId:categoryId) {
            self.searchVw.isHidden = self.listViewModel.productBody?.count == 0 ? true : false
            self.tblVw.reloadData()
        }
   }
    
    func setDarkModelayout() {
        if traitCollection.userInterfaceStyle == .dark {
          backBtn.tintColor = .white
        } else {
            backBtn.tintColor = .black
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            backBtn.tintColor = .white
        } else {
            backBtn.tintColor = .black
        }
    }
    
}

extension ShareProductListVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if let searchBarText = textField.text,
           let textRange = Range(range, in: searchBarText) {
            let updatedText = searchBarText.replacingCharacters(in: textRange, with: string)
            let trimmedString = updatedText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\n", with: "")
            if trimmedString == "" {
                self.listViewModel.productBody = self.listViewModel.filterProductBody
            } else {
                self.listViewModel.productBody = self.listViewModel.filterProductBody?.filter { val in
                    val.name?.lowercased().contains(trimmedString.lowercased()) ?? false
                }
            }
            self.tblVw.reloadData()
        }
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
}


extension ShareProductListVC: SkeletonTableViewDelegate, SkeletonTableViewDataSource {
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
        return "ShareEarnTVC"
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
}

extension ShareProductListVC :  UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.listViewModel.productBody?.count == 0 {
            tableView.setNoDataMessage(NSLocalizedString("No product found",comment: ""), txtColor: .white)
        } else {
            tableView.backgroundView = nil
        }
        return self.listViewModel.productBody?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "ShareEarnTVC") as? ShareEarnTVC else {
            return UITableViewCell()
        }
        cell.listing = self.listViewModel.productBody?[indexPath.row]
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let productId = self.listViewModel.productBody?[indexPath.row].id {
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ShareProductVC") as? ShareProductVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}

extension ShareProductListVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource {
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
        return "MarketPlaceCatCVC"
    }
    func collectionSkeletonView(_ skeletonView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }
    
}

extension ShareProductListVC :  UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.catListBody?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "MarketPlaceCatCVC", for: indexPath ) as? MarketPlaceCatCVC else {
            return UICollectionViewCell()
        }
        cell.categoryListing =  self.catListBody?[indexPath.row]
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedCatId = self.catListBody?[indexPath.row].id ?? 0
        self.listApiCall(type: self.selectedType,categoryId: self.catListBody?[indexPath.row].id ?? 0)
       
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    return CGSize(width: (collectionView.frame.size.width / 2.5) - 10 , height: 170)
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
}

extension ShareProductListVC {
    
    private func translateText(text: String,onSuccess:@escaping((String)->())) {
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    onSuccess(translatedText ?? "")
                 } else {
                     onSuccess(text)
                }
            }
        }
    }
    
    private func translateText(text: String, label: UILabel) {
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    label.text = translatedText
                 } else {
                    label.text = text
                }
            }
        }
    }
}

class MultilineSegmentedControl: UISegmentedControl {
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = 0
    }
    
    override func didMoveToSuperview() {
        for segment in subviews {
            for subview in segment.subviews {
                if let segmentLabel = subview as? UILabel {
                    segmentLabel.numberOfLines = 2
                }
            }
        }
    }
}

