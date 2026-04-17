//
//  MarketPlaceVC.swift
//  TapTap
//
//  Created by cqlm2 on 28/03/24.
//

import UIKit
import ShazamKit

class MarketPlaceVC: UIViewController {
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var creditslbl: UILabel!
    @IBOutlet weak var creditsAmountlbl: UILabel!
    @IBOutlet weak var earnedAmountLbl: UILabel!
    @IBOutlet weak var earnedLbl: UILabel!
    @IBOutlet weak var searchTf : UITextField!
    @IBOutlet weak var segemntCntrl: UISegmentedControl!
    
    var authViewModel = AuthViewModel()
    var viewModel = ProductDetailsOrListViewModel()
    var body : MarketPlaceBody?
    var searchBody : MarketPlaceBody?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        segemntCntrl.selectedSegmentIndex = 1
        let font = UIFont.boldSystemFont(ofSize: 14)
        segemntCntrl.setTitleTextAttributes([NSAttributedString.Key.font : font], for: .normal)
        segemntCntrl.setTitleTextAttributes([NSAttributedString.Key.font : font], for: .selected)
        searchTf.returnKeyType = .done
        tblVw.delegate = self
        tblVw.dataSource = self
        searchTf.delegate = self
        getListing()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        segemntCntrl.selectedSegmentIndex = Store.userDetails?.role == 3 ? 0 : 1
    }

    ///  MarketPlace Api data setup
    func getListing(){
        viewModel.getMarketPlaceListAPI { response in
            self.body = response
            self.searchBody = response
            self.userImgVw.LoadImage(baseUrl: "", imageUrl: response?.user?.userImage ?? "",color: .grayLarge)
            self.userName.text = response?.user?.username ?? ""
            self.creditsAmountlbl.text = "$ \(response?.user?.wallet?.description ?? "0")"
            self.earnedAmountLbl.text = (response?.user?.takenToday?.description ?? "0")
            self.tblVw.reloadData()
            self.tblVw.isHidden = false
        }
    }
    
    @IBAction func segmentAction(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0 {
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "CreateStorePopupVC") as? CreateStorePopupVC else { return }
            vc.modalPresentationStyle = .overCurrentContext
            vc.createStore = { [weak self] isCreate in
               guard let self = self else { return }
               if !isCreate {
                   sender.selectedSegmentIndex = 1
               } else {
                   authViewModel.changeRoleAPI(role: 3) {
                       Store.userDetails?.role = 3
                       selectType = "seller"
                       selectTypeInt = 3
                       self.rootPush(Index: 1, explorePopupValue: true)
                   }
               }
           }
          self.present(vc, animated: true)
        } else {
            authViewModel.changeRoleAPI(role: 1) {
                Store.userDetails?.role = 1
                selectType = "personal"
                selectTypeInt = 1
                self.rootPush(Index: 1, explorePopupValue: false)
            }
        }
    }
    
    @objc func btnSeeAll(_ sender : UIButton) {
        if let body {
            guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "ViewAllActegoriesVC") as? ViewAllActegoriesVC else { return }
            vc.body = body
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}


extension MarketPlaceVC :  UITableViewDelegate, UITableViewDataSource {
  
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "MarketPlaceTVC" ) as? MarketPlaceTVC else {
            return UITableViewCell()
        }
        cell.initializeCellData(dataBody: self.body)
        cell.titleLbl.isHidden = indexPath.row == 2 ? false : true
        cell.btnSeeAll.tag = indexPath.row
        cell.btnSeeAll.addTarget(self, action: #selector(btnSeeAll(_:)), for: .touchUpInside)
        cell.collVw.tag = indexPath.row
        if indexPath.row == 0 {
            cell.collHeight.constant = 170
            cell.collVw.isPagingEnabled = false
            cell.layoutIfNeeded()
            cell.topVw.isHidden = false
            cell.seeAllVw.isHidden = false
            cell.titleLbl.text = ""
            cell.catCallBack = { index in
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                if let vc = stry.instantiateViewController(identifier: "MarketPlaceDetailVC") as? MarketPlaceDetailVC {
                    vc.catId = self.body?.selectedCategories?[index].id ?? 0
                    vc.catName = self.body?.selectedCategories?[index].name ?? ""
                    vc.catImage = self.body?.selectedCategories?[index].image ?? ""
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
        } else if indexPath.row == 1 {
            cell.collHeight.constant = 150
            cell.layoutIfNeeded()
            cell.collVw.isPagingEnabled = true
            cell.topVw.isHidden = true
            cell.titleLbl.text = ""
        } else {
            cell.collHeight.constant = 214
            cell.layoutIfNeeded()
            cell.topVw.isHidden = false
            cell.collVw.isPagingEnabled = false
            self.translateText(text: "OFFER OF THE DAY", label: cell.titleLbl)
            //cell.titleLbl.text = "OFFER OF THE DAY"
            cell.seeAllVw.isHidden = true
            cell.catCallBack = { index in
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = stry.instantiateViewController(withIdentifier: "ProductDetailsVC") as? ProductDetailsVC else { return }
                vc.productId = self.body?.latestOffers?[index].id ?? 0
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
        return cell
    }
}

extension MarketPlaceVC :  UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "ProductSearchVC") as? ProductSearchVC else { return false}
        self.navigationController?.pushViewController(vc, animated: true)
        return false
    }
    
}

extension MarketPlaceVC {
    private func translateText(text: String,label: UILabel) {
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

class RoundedSegmentedControl: UISegmentedControl {
    private let segmentInset: CGFloat = 2
    private let segmentImage: UIImage? = UIImage(color: AppColors.yellowNew.value)

    override func didMoveToSuperview() {
        for segment in subviews {
            for subview in segment.subviews {
                if let segmentLabel = subview as? UILabel {
                    segmentLabel.numberOfLines = 2
                }
            }
        }
    }
    
    override func layoutSubviews(){
        super.layoutSubviews()

        //background
        layer.cornerRadius = bounds.height/2
        //foreground
        let foregroundIndex = numberOfSegments
        if subviews.indices.contains(foregroundIndex), let foregroundImageView = subviews[foregroundIndex] as? UIImageView {
            foregroundImageView.bounds = foregroundImageView.bounds.insetBy(dx: segmentInset, dy: segmentInset)
            foregroundImageView.image = segmentImage
            foregroundImageView.layer.removeAnimation(forKey: "SelectionBounds")
            foregroundImageView.layer.masksToBounds = true
            foregroundImageView.layer.cornerRadius = foregroundImageView.bounds.height/2
        }
    }
}

extension UIImage {
    
    //creates a UIImage given a UIColor
    public convenience init?(color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) {
        let rect = CGRect(origin: .zero, size: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0.0)
        color.setFill()
        UIRectFill(rect)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
    
        guard let cgImage = image?.cgImage else { return nil }
        self.init(cgImage: cgImage)
    }
}


