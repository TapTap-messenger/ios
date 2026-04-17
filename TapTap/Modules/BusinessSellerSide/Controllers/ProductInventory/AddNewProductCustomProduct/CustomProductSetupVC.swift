//
//  CustomProductSetupVC.swift
//  TapTap
//
//  Created by cql199 on 25/07/22.
//

import UIKit

class CustomProductSetupVC: UIViewController {
    
    //MARK: - Outlets
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var collView: UICollectionView!
    
    //MARK: - Variables
    var collArr = [NSLocalizedString("Intial Setup", comment: ""), NSLocalizedString("Attributes and specifications", comment: "") ,NSLocalizedString("Ship", comment: ""), NSLocalizedString("Media", comment: "") , NSLocalizedString("Duration", comment: ""),NSLocalizedString("Options and tags", comment: "")]
    var indexx  = Int()
    var productBody : GetProductListingModelBody?
    private var viewModelPostData = ProductDetailsOrListViewModel()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        pushToInitalSetupVC()
//        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnAddIntialSetup(_ sender: UIButton) {
        self.navigationController?.popViewController(animated:true)
    }
    
    @IBAction func btnAttributes(_ sender: UIButton) {
        self.navigationController?.popViewController(animated:true)
    }
    
    @IBAction func btnOptionAndTags(_ sender: UIButton) {
        self.navigationController?.popViewController(animated:true)
    }
    
    @IBAction func btnShipp(_ sender: UIButton) {
        self.navigationController?.popViewController(animated:true)
    }
    
    @IBAction func pop(_ sender: UIButton) {
      let stry = UIStoryboard(name: "Main", bundle: nil)
      let vc = stry.instantiateViewController(withIdentifier:  "ProductInventoryVC") as! ProductInventoryVC
      self.navigationController?.pushViewController(vc, animated: false)
    }
    
}

//MARK: - Extension Collection View
extension CustomProductSetupVC : UICollectionViewDelegate , UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return collArr.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = self.collView.dequeueReusableCell(withReuseIdentifier: "CustomProductSetupCVC", for: indexPath) as! CustomProductSetupCVC
        cell.lblName.text = self.collArr[indexPath.row]
        if indexx == 0 {
            pushToInitalSetupVC()
        } else if indexx == 1 {
            pushToAttributesAndSpecificationsVC()
        } else if indexx == 2 {
            pushToShippingVC()
        } else if indexx == 3 {
            pushToMediaCustomProductVC()
        } else if indexx == 4 {
            pushToDurationVC()
        } else if indexx == 5 {
            pushToOptionsAndTagsVC()
        }
        if indexPath.row == self.indexx {
            cell.imgView.tintColor = AppColors.appColor.value
            cell.lblName.textColor = AppColors.appColor.value
        }else{
            if traitCollection.userInterfaceStyle == .dark {
                cell.imgView.tintColor = .white
                cell.lblName.textColor = .white
            }
            else {
                cell.imgView.tintColor = .black
                cell.lblName.textColor = .black
            }
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
      if indexPath.row == 0 {
            indexx = indexPath.row
            collView.reloadData()
        }
        
        if indexPath.row == 1 {
            if AddProductSingleTon.shared.initialComplete == true {
                indexx = indexPath.row
                collView.reloadData()
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.incompleteInitial.rawValue, comment: ""))
            }
        }


        if indexPath.row == 2 {
            if AddProductSingleTon.shared.attributeComplete == true {
                indexx = indexPath.row
                collView.reloadData()

            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.incompleteAttribute.rawValue, comment: ""))
            }
        }


        if indexPath.row == 3 {
            if AddProductSingleTon.shared.shipComplete == true {
                indexx = indexPath.row
                collView.reloadData()
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.incompleteShip.rawValue, comment: ""))
            }
        }

        if indexPath.row == 4 {
            if AddProductSingleTon.shared.mediaComplete == true {
                indexx = indexPath.row
                collView.reloadData()
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.incompleteMedia.rawValue, comment: ""))
            }
        }

        if indexPath.row == 5 {
            if AddProductSingleTon.shared.durationComplete == true {
                indexx = indexPath.row
                collView.reloadData()
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.incompleteMedia.rawValue, comment: ""))
            }
        }
        
    }
}

//MARK: - CONTAINER VIEW
extension CustomProductSetupVC{
    func addSubView(storyBoard:String,controllerName:String){
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        let storyBoard = UIStoryboard(name: storyBoard, bundle: nil)
        let showVC = storyBoard.instantiateViewController(withIdentifier: "\(controllerName)")
        showVC.view.frame = CGRect(x: 0, y: 0, width: self.containerView.frame.size.width, height: self.containerView.frame.size.height)
        containerView.addSubview(showVC.view)
        self.addChild(showVC)
    }
}

//MARK: - FUNCTIONS
extension CustomProductSetupVC {

    private func pushToInitalSetupVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        guard let vc = self.storyboard?.instantiateViewController(identifier: "InitalSetupVC") as? InitalSetupVC else {return}
        self.addChild(vc)
        vc.callBack = {
            self.indexx =  1
            self.pushToAttributesAndSpecificationsVC()
            self.scrollColl(index: 1)
            self.collView.reloadData()
        }
        vc.productBody = self.productBody
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    private func pushToAttributesAndSpecificationsVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        guard let vc = self.storyboard?.instantiateViewController(identifier: "AttributesAndSpecificationsVC") as? AttributesAndSpecificationsVC else {return}
        self.addChild(vc)
        vc.callBack = {
            self.indexx = 2
            self.pushToShippingVC()
            self.scrollColl(index: 2)
            self.collView.reloadData()
        }
        vc.productBody = self.productBody
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    private func pushToOptionsAndTagsVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        guard let vc = self.storyboard?.instantiateViewController(identifier: "OptionsAndTagsVC") as? OptionsAndTagsVC else {return}
        self.addChild(vc)
        vc.productBody = self.productBody
        vc.view.frame = containerView.bounds
//        vc.callBack = {
//            self.indexx = 3
//            self.pushToShippingVC()
//            self.scrollColl(index: 3)
//            self.collView.reloadData()
//        }
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    
    private func pushToShippingVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        guard let vc = self.storyboard?.instantiateViewController(identifier: "ShippingVC") as? ShippingVC else {return}
        self.addChild(vc)
        vc.callBack = {
            self.indexx = 3
            self.pushToMediaCustomProductVC()
            self.scrollColl(index: 3)
            self.collView.reloadData()
        }
        vc.productBody = self.productBody
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    private func pushToMediaCustomProductVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        guard let vc = self.storyboard?.instantiateViewController(identifier: "MediaCustomProductVC") as? MediaCustomProductVC else {return}
        self.addChild(vc)
        vc.callBack = {
            self.indexx = 4
            self.pushToDurationVC()
            self.scrollColl(index: 5)
            self.collView.reloadData()
        }
        vc.productBody = self.productBody
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
        private func pushToDurationVC() {
        containerView.subviews.forEach({ $0.removeFromSuperview() })
        guard let vc = self.storyboard?.instantiateViewController(identifier: "DurationVC") as? DurationVC else {return}
        self.addChild(vc)
            vc.callBack = {
                self.indexx = 5
                self.pushToOptionsAndTagsVC()
                self.scrollColl(index: 5)
                self.collView.reloadData()
            }
            vc.productBody = self.productBody
        vc.view.frame = containerView.bounds
        containerView.addSubview(vc.view)
        vc.didMove(toParent: self)
    }
    
    private func scrollColl(index: Int){
        let nextItem: IndexPath = IndexPath(item: index, section: 0)
        self.collView.scrollToItem(at: nextItem, at: .centeredHorizontally, animated: true)
    }
}
