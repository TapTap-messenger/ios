//
//  SideMenuTableVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit

//MARK: - GLOBAL VARIABLE
var sidemenuVar = Int()

protocol SideMenuDelegate: AnyObject {
    func removeSideMenu()
}

class SideMenuTableVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var menuTableView: UITableView!
    
    //MARK: - VARIABLES
    weak var delegate: SideMenuDelegate?
    var callBack : ((Int,Int)->())?
    //MARK: - VARIABLES
    //Business account
    var arrayHeader = [NSLocalizedString("SHOP", comment: ""),NSLocalizedString("SHIPPING", comment: ""),NSLocalizedString("SALES", comment: ""),NSLocalizedString("PROMOTIONS", comment: ""),NSLocalizedString("REPORTS/REPORT", comment: ""),NSLocalizedString("PROFILE", comment: "")]
    var arrayShop = [NSLocalizedString("Manage your shop", comment: ""),NSLocalizedString("Product inventory", comment: ""),NSLocalizedString("Product Tags (Keywords)", comment: ""),NSLocalizedString("Product options", comment: ""),NSLocalizedString("Tax categories", comment: ""),NSLocalizedString("Requests", comment: "")]
    var arrayShopImg = [UIImage(named: "1"),UIImage(named: "Group 386"),UIImage(named: "tags"),UIImage(named: "Path 143"),UIImage(named: "5"),UIImage(named: "6")]
    var arrayShipping = [NSLocalizedString("Shipping profiles", comment: "")]
    var arrayShippingImg = [UIImage(named: "car")]
    var arraySales = [NSLocalizedString("Orders", comment: ""),NSLocalizedString("Cancellation requests", comment: ""),NSLocalizedString("Return requests", comment: "")]
    var arrarySalesImg = [UIImage(named: "orders"),UIImage(named: "cancel"),UIImage(named: "return")]
    var arrayPromotions = [NSLocalizedString("Special offer", comment: ""),NSLocalizedString("Volume discount", comment: ""),NSLocalizedString("Similar products", comment: "")]
    var arrayPromotionsImg = [UIImage(named: "11"),UIImage(named: "12"),UIImage(named: "13")]
    var arrayReports = [NSLocalizedString("Sale report", comment: ""),NSLocalizedString("Products Performance Report", comment: ""),NSLocalizedString("Products inverntory", comment: "")]
    var arrayReportsImg = [UIImage(named: "Group 427"),UIImage(named: "15"),UIImage(named: "16")]
    var arrayProfile = [NSLocalizedString( "My Network",comment: ""),NSLocalizedString("Change Account",comment: ""),NSLocalizedString("Blocked Users",comment: ""),NSLocalizedString("My account", comment: ""),NSLocalizedString("More user", comment: ""),NSLocalizedString("Escrow Policy", comment: ""),NSLocalizedString("Messages", comment: ""),NSLocalizedString("My credits / balance", comment: ""),NSLocalizedString("Change Language", comment: "")]
    var arrayProfileImg = [UIImage(named: "myNetwork"),UIImage(named: "changeAccount"),UIImage(systemName: "person.crop.circle.fill.badge.xmark"),UIImage(named: "17"),UIImage(named: "17"),UIImage(named: "escrow"),UIImage(named: "6"),UIImage(named: "19"),UIImage(named: "Change language"),UIImage(named: "20"),UIImage(named: "20")]
    
    //  Personal
    //NSLocalizedString("ORDERS", comment: ""),NSLocalizedString("OFFERS & BONUS", comment: ""),NSLocalizedString("GENERALLY", comment: ""),
    var arrayPersonalHeader = [NSLocalizedString("PAGES", comment: ""),NSLocalizedString("PROFILE", comment: "")]
   // var arrayPersonalOrders = [NSLocalizedString("Orders", comment: ""),NSLocalizedString("Cancellation requests", comment: ""),NSLocalizedString("Returns", comment: "")]
   // var arrayPersonalOrdersImg = [UIImage(named: "16"),UIImage(named: "cancel"),UIImage(named:"Group 928")]
  //  var arrayPersonalOffersAndBouns = [NSLocalizedString("Share & earn", comment: "")]
  //  var arrayPersonalOffersAndBounsImg = [UIImage(named: "dollar-symbol (2)")]
   // var arrayPersonalGenerally = [NSLocalizedString("Update Category", comment: ""),NSLocalizedString("Messages with sellers", comment: ""),NSLocalizedString("My credits/ balance", comment: ""),NSLocalizedString("My Cards", comment:""),NSLocalizedString("Wishlist", comment: "")]
    
    
   // var arraryPersonalGenerallyImg = [UIImage(named: "Group 399"),UIImage(named: "Group 399"),UIImage(named: "Group 935"),UIImage(named: "Group 935"),UIImage(named: "Path 335")]
    var arrayPersonalPages = [NSLocalizedString("About", comment: ""),NSLocalizedString("Privacy Policy", comment: ""),NSLocalizedString("Terms and Conditions", comment: ""),NSLocalizedString("Escrow Policy", comment: "")]
    var arraryPersonalPagesImg = [UIImage(named: "message"),UIImage(named: "privacy-policy (1)"),UIImage(named: "terms-and-conditions (3)"),UIImage(named: "terms-and-conditions (3)")]
    
    //NSLocalizedString("Change Account",comment: "")NSLocalizedString("Manage addresses", comment: ""),
    var arraryPersonalProfile = [NSLocalizedString("My Network",comment: ""),NSLocalizedString("Blocked Users",comment: ""),NSLocalizedString("Change Language", comment: "")]
    //UIImage(named: "changeAccount"),UIImage(named: "Group 1284"),,NSLocalizedString("Update credentials", comment: ""),NSLocalizedString("Reset Password", comment: "")
    var arraryPeronalProfileImg = [UIImage(named: "myNetwork"),UIImage(systemName: "person.crop.circle.fill.badge.xmark"),UIImage(named: "Change language")]
    //,UIImage(named: "Group 1285"),UIImage(named: "Group 1285")
    
    //MARK: - VIEW LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        menuTableView.delegate = self
        menuTableView.dataSource = self
        self.menuTableView.reloadData()
        sidemenuVar = 1
        setDarkModelayout()
    }
    
    
    
    //MARK: - ACTION
    @IBAction func btnExit(_ sender: UIButton) {
       // self.dismiss(animated: false){
       // }
           // self.removeMenu {
           // }
       
       // delegate?.removeSideMenu()
        self.dismiss(animated: false)
    }
    @IBAction func btnHideTable(_ sender: UIButton) {
        self.dismiss(animated: false)
      //  self.dismiss(animated: false){
//            self.removeMenu {
//            }
       // }
      // delegate?.removeSideMenu()
    }
//
//    //MARK: - FUNCTION
    func setDarkModelayout(){
        let cell = menuTableView.cellForRow(at: IndexPath(row: 1, section: 0)) as! SideMenuTVC
        if traitCollection.userInterfaceStyle == .dark {
            cell.iconImages.tintColor = .white
        } else {
            cell.iconImages.tintColor = .black
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        let cell = menuTableView.cellForRow(at: IndexPath(row: 0, section: 0)) as! SideMenuTVC
        if traitCollection.userInterfaceStyle == .dark {
            cell.iconImages.tintColor = .white
        } else {
            cell.iconImages.tintColor = .black
        }
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE , DATASOURCE , DIDSELECT
extension SideMenuTableVC : UITableViewDelegate,UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if selectType == "seller" {
            return arrayHeader.count
        } else {
            return arrayPersonalHeader.count
        }
        
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        //MARK: - Seller Side
        if selectType == "seller" {
            if section == 0 {
                return arrayShop.count
            } else if section == 1 {
                return arrayShipping.count
            } else if section == 2 {
                return arraySales.count
            } else if section == 3 {
                return arrayPromotions.count
            } else if section == 4 {
                return arrayReports.count
            } else {
                return arrayProfile.count
            }
        }
        
        //MARK: - Personal Side
        else {
//            if section == 0 {
//                return arrayPersonalOrders.count
//            } else if section == 1 {
//                return arrayPersonalOffersAndBouns.count
//            } else if section == 2 {
//                return arrayPersonalGenerally.count
//            } else
            if section == 0 {
                return arrayPersonalPages.count
            } else {
                return arraryPersonalProfile.count
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
        // set mode
        if traitCollection.userInterfaceStyle == .dark {
            cell.iconImages.tintColor = .white
//            cell.iconImages.backgroundColor = .white
        } else {
            cell.iconImages.tintColor = .black
//            cell.iconImages.backgroundColor = .black
        }
        //MARK: - Seller Side
        if selectType == "seller" {
            switch indexPath.section {
            case 0:
                cell.lblSideNames.text = arrayShop[indexPath.row]
                cell.lightGrayView.isHidden = true
                cell.iconImages.image = arrayShopImg[indexPath.row]
                if indexPath.row == 5 {
                    cell.lightGrayView.isHidden = false
                }
            case 1:
                cell.lblSideNames.text = arrayShipping[indexPath.row]
                cell.lightGrayView.isHidden = false
                cell.iconImages.image = arrayShippingImg[indexPath.row]
            case 2:
                cell.lblSideNames.text = arraySales[indexPath.row]
                cell.iconImages.image = arrarySalesImg[indexPath.row]
                cell.lightGrayView.isHidden = true
                if indexPath.row == 2 {
                    cell.lightGrayView.isHidden = false
                }
            case 3:
                cell.lblSideNames.text = arrayPromotions[indexPath.row]
                cell.lightGrayView.isHidden = true
                cell.iconImages.image = arrayPromotionsImg[indexPath.row]
                if indexPath.row == 2 {
                    cell.lightGrayView.isHidden = false
                }
            case 4:
                cell.lblSideNames.text = arrayReports[indexPath.row]
                cell.iconImages.image = arrayReportsImg[indexPath.row]
                cell.lightGrayView.isHidden = true
                if indexPath.row == 2 {
                    cell.lightGrayView.isHidden = false
                }
            default:
                cell.lblSideNames.text = arrayProfile[indexPath.row]
                cell.iconImages.image = arrayProfileImg[indexPath.row]
                cell.lightGrayView.isHidden = true
                if indexPath.row == 6 {
                    cell.lightGrayView.isHidden = false
                }
            }
            return cell
        }
        
        //MARK: - Personal side
        else {
            switch indexPath.section {
//            case 0:
//                cell.lblSideNames.text = arrayPersonalOrders[indexPath.row]
//                cell.lightGrayView.isHidden = true
//                cell.iconImages.image = arrayPersonalOrdersImg[indexPath.row]
//                if indexPath.row == 2 {
//                    cell.lightGrayView.isHidden = false
//                }
//            case 1:
//                cell.lblSideNames.text = arrayPersonalOffersAndBouns[indexPath.row]
//                cell.lightGrayView.isHidden = false
//                cell.iconImages.image = arrayPersonalOffersAndBounsImg[indexPath.row]
//                
//            case 2:
//                cell.lblSideNames.text = arrayPersonalGenerally[indexPath.row]
//                cell.lightGrayView.isHidden = true
//                cell.iconImages.image = arraryPersonalGenerallyImg[indexPath.row]
//                if indexPath.row == 4 {
//                    cell.lightGrayView.isHidden = false
//                }
            case 0:
                cell.lblSideNames.text = arrayPersonalPages[indexPath.row]
                cell.lightGrayView.isHidden = true
                cell.iconImages.image = arraryPersonalPagesImg[indexPath.row]
                if indexPath.row == 3 {
                    cell.lightGrayView.isHidden = false
                }
            default :
                cell.lblSideNames.text = arraryPersonalProfile[indexPath.row]
                cell.lightGrayView.isHidden = true
                cell.iconImages.image = arraryPeronalProfileImg[indexPath.row]
              //  if indexPath.row == 1 {
                   // cell.lightGrayView.isHidden = false
               // }
            }
            return cell
        }
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if selectType == "seller" {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SideMenuTableHeaderTVC") as! SideMenuTableHeaderTVC
            cell.lblHeader.text = arrayHeader[section]
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SideMenuTableHeaderTVC") as! SideMenuTableHeaderTVC
            cell.lblHeader.text = arrayPersonalHeader[section]
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 40
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
       // self.menuTableView.reloadData()
        self.dismiss(animated: false){
            self.callBack?(indexPath.row, indexPath.section)
        }
        //MARK: - Seller Side
//        if selectType == "seller" {
//            if  indexPath.row == 0 && indexPath.section == 0 {
//                removeMenu {
//                    
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ShopDetailsVC") as! ShopDetailsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if  indexPath.row == 1 && indexPath.section == 0{
//                sidemenuVar = 2
//                 removeMenu {
//                   let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                   cell.lblSideNames.textColor = UIColor(named: "appColor")
//                   let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ProductInventoryVC") as! ProductInventoryVC
//                   self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 0 {
//                sidemenuVar = 3
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ProductTagVC") as! ProductTagVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 3 && indexPath.section == 0 {
//                sidemenuVar = 4
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ProductOptionsVC") as! ProductOptionsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 4 && indexPath.section == 0 {
//                sidemenuVar = 5
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "TaxCategoriesVC") as! TaxCategoriesVC
//                    self.navigationController?.pushViewController(vc, animated: true)
//                }
//            }
//            else if indexPath.row == 5 && indexPath.section == 0 {
//                sidemenuVar = 6
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "RequestsVC") as! RequestsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
////            else if indexPath.row == 6 && indexPath.section == 0 {
////
////            }
//            else if indexPath.row == 0 && indexPath.section == 1 {
//                sidemenuVar = 7
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ShippingProfileVC") as! ShippingProfileVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 2 {
//                sidemenuVar = 8
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "OrdersVC") as! OrdersVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 2 {
//                sidemenuVar = 9
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "CancellationRequestsVC") as! CancellationRequestsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 2 {
//                sidemenuVar = 10
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ReturnRequestVC") as! ReturnRequestVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 3 {
//                sidemenuVar = 11
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "SpecialOffersVC") as! SpecialOffersVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 3 {
//                sidemenuVar = 12
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "VolumeDiscountVC") as! VolumeDiscountVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 3 {
//                sidemenuVar = 13
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "SimilarProductVC") as! SimilarProductVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 4 {
//                sidemenuVar = 14
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "SaleReportVC") as! SaleReportVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            //qdas
//            else if indexPath.row == 1 && indexPath.section == 4 {
//                sidemenuVar = 15
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ProductPerformanceReportVC") as! ProductPerformanceReportVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 4 {
//                sidemenuVar = 16
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ProductInventoryReportVC") as! ProductInventoryReportVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 5 {
//                sidemenuVar = 17
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "MyAccountProfileVC") as! MyAccountProfileVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 5 {
//                sidemenuVar = 18
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "MoreUserVC") as! MoreUserVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 5 {
//                sidemenuVar = 19
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
//                    vc.varCount = 5
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 3 && indexPath.section == 5 {
//                sidemenuVar = 20
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "MessagesAndStoryProfileVC") as! MessagesAndStoryProfileVC
//                    self.tabBarController?.selectedIndex = 1
//                    vc.hidesBottomBarWhenPushed = false
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 4 && indexPath.section == 5 {
//                sidemenuVar = 21
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "MyCreditsAndBalanceVC") as! MyCreditsAndBalanceVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            } else if indexPath.row == 5 && indexPath.section == 5 {
//                sidemenuVar = 22
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "SelectLanguageVC") as! SelectLanguageVC
//                    vc.isFrom = .SideMenu
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 6 && indexPath.section == 5 {
//                sidemenuVar = 23
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "UpdateCredentialsVC") as! UpdateCredentialsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }}
//        }
//        
//        //MARK: - Personal side
//        else {
//            if indexPath.row == 0 && indexPath.section == 0 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "OrdersVC") as! OrdersVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 0 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "CancellationRequestsVC") as! CancellationRequestsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 0 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ReturnRequestVC") as! ReturnRequestVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            //            else if indexPath.row == 3 && indexPath.section == 0 {
//            //                removeMenu {
//            //                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//            //                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//            //                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ReturnRequestVC") as! ReturnRequestVC
//            //                    self.navigationController?.pushViewController(vc, animated: false)
//            //                }
//            //            }
//            else if indexPath.row == 0 && indexPath.section == 1 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "ShareProductListVC") as! ShareProductListVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 2 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "SelectCatVC") as! SelectCatVC
//                    vc.isMenuBtn = true
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 2 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "MessagesAndStoryProfileVC") as! MessagesAndStoryProfileVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 2 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "MyCreditsAndBalanceVC") as! MyCreditsAndBalanceVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 3 && indexPath.section == 2 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "CreditCardVC") as! CreditCardVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 4 && indexPath.section == 2 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "WishListPersonalVC") as! WishListPersonalVC
//                    vc.isSideMenu = true
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 3 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
//                    vc.varCount = 1
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 3 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
//                    vc.varCount = 2
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 2 && indexPath.section == 3 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
//                    vc.varCount = 3
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 3 && indexPath.section == 3 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
//                    vc.varCount = 5
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 0 && indexPath.section == 4 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "ManageAddressVC") as! ManageAddressVC
//                    //vc.varCount = 1
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else if indexPath.row == 1 && indexPath.section == 4 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "SelectLanguageVC") as! SelectLanguageVC
//                    vc.isFrom = .SideMenu
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//                
//            } else if indexPath.row == 2 && indexPath.section == 4 {
//                removeMenu {
//                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
//                    cell.lblSideNames.textColor = UIColor(named: "appColor")
//                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier:  "UpdateCredentialsVC") as! UpdateCredentialsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//        }
        self.menuTableView.reloadData()
    }
}


