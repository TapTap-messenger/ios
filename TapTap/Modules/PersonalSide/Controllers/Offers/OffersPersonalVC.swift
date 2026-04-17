//
//  OffersPersonalVC.swift
//  TapTap
//
//  Created by cql199 on 18/08/22.
//

import UIKit
import SkeletonView

class OffersPersonalVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet weak var btnBack: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel =  UserOfferListModel()
    private var dataList : [LatestOfferModelBody]?
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        listApiCall()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

//MARK: - EXTENSION UITABLEVIEW DELEGATE DATASOURCE
extension OffersPersonalVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 4
        }
        else {
            return dataList?.count ?? 0
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OffersPersonalTVC") as! OffersPersonalTVC
        
        //Set animation
        if isAnimation {
            cell.imgProduct.showAnimatedGradientSkeleton()
            cell.lblTitle.showAnimatedGradientSkeleton()
            cell.lblDisscount.showAnimatedGradientSkeleton()
            cell.lblVolumeDis.showAnimatedGradientSkeleton()
            cell.lblCurrentPrice.showAnimatedGradientSkeleton()
            cell.backView.showAnimatedGradientSkeleton()
        }
        else {
            cell.imgProduct.hideSkeleton()
            cell.lblTitle.hideSkeleton()
            cell.lblDisscount.hideSkeleton()
            cell.lblVolumeDis.hideSkeleton()
            cell.lblCurrentPrice.hideSkeleton()
            cell.backView.hideSkeleton()
            
            //------- Set data
            cell.imgProduct.imageLoad2(imageUrl: dataList?[indexPath.row].image ?? "")
            if let name = dataList?[indexPath.row].name {
                self.translateText(text: name, lable: cell.lblTitle)
                //cell.lblTitle.text = name
            }
            if let mrp = dataList?[indexPath.row].mrp {
                cell.lblCurrentPrice.text = "$ \(mrp)"
            }
            if let specialOffer = dataList?[indexPath.row].specialOffer {
                if specialOffer == "" {}else {
                    self.translateText(text: "\(specialOffer) % Special offer)", lable: cell.lblDisscount)
                    //cell.lblDisscount.text = specialOffer + "% Special offer"
                }
            }
            if let volumeDiscount = dataList?[indexPath.row].volumeDiscount {
                if volumeDiscount == "" {}
                else {
                    self.translateText(text: "($"+"\(volumeDiscount)"+" Volume Dis.)", lable: cell.lblVolumeDis)
                   // cell.lblVolumeDis.text = "($"+"\(volumeDiscount)"+" Volume Dis.)"
                }
            }
        }
        
        //--------------
        return cell
    }
}

//MARK: - API LIST
extension OffersPersonalVC {
    private func listApiCall(){
        viewModel.userOfferListApi { data in
            self.isAnimation = false
            self.dataList = data ?? [LatestOfferModelBody]()
            if self.dataList?.isEmpty == true {
                self.tblView.setNoDataMessage("No offer found", txtColor: .white)
            }else {
                self.tblView.backgroundView = nil
            }
            self.tblView.reloadData()
        }
    }
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            btnBack.tintColor = .white
        } else {
            btnBack.tintColor = .black
        }
    }
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnBack.tintColor = .white
        } else {
            btnBack.tintColor = .black
        }
    }}
extension OffersPersonalVC {
    private func translateText(text: String,lable: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { translatedText, error in
            DispatchQueue.main.async {
                if error == nil {
                    lable.text = translatedText
                } else {
                    lable.text = text
                }
            }
        }
    }
}
