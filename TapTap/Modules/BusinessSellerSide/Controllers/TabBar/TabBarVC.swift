//
//  TabBarVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class TabBarVC: UITabBarController {
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        self.viewControllers?.insert(walletTab(), at: 2)
    }
    
    
    //MARK: CONTROLELRS
    func walletTab() -> UIViewController {
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        let vc = stry.instantiateViewController(withIdentifier: "TokenListVC") as! TokenListVC
        vc.tabBarItem = getItem(active: "walletSelected", inactive: "wallet 1")
        let navController = UINavigationController(rootViewController: vc)
        navController.navigationBar.isHidden = true
        return navController
    }
    
    
    func animateTabBarItem(_ item: UITabBarItem) {
        guard let tabBarItemView = item.value(forKey: "view") as? UIView else { return }
        
        let bounceAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        bounceAnimation.values = [1.0, 1.2, 0.9, 1.0]
        bounceAnimation.keyTimes = [0.0, 0.4, 0.7, 1.0]
        bounceAnimation.duration = 0.3
        tabBarItemView.layer.add(bounceAnimation, forKey: "bounceAnimation")
    }
}

//MARK: - get tab bar item
func getItem(title:String = "",active:String,inactive:String) -> UITabBarItem {
    let icon = UITabBarItem(title: title, image: UIImage(named: inactive), selectedImage: UIImage(named: active))
    return icon
}

//MARK: - EXTENSION REMOVE MENU
extension UIViewController {
    func removeMenu(onSuccess:@escaping (()->())){
        onSuccess()
    }
    
    func showSellerMenu() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let vcToShow = storyBoard.instantiateViewController(withIdentifier: "SideMenuTableVC") as! SideMenuTableVC
        vcToShow.delegate = self as? SideMenuDelegate
        presentAnimation()
        vcToShow.callBack = { row, section in
            self.navigateSideMenu(row: row, section: section)
            
        }
        vcToShow.modalPresentationStyle = .overFullScreen
        self.present(vcToShow, animated: false)
    }
    
    
    func navigateSideMenu(row:Int, section: Int){
        if selectType == "seller" {
            if row == 0 && section == 0 {
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ShopDetailsVC") as! ShopDetailsVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if  row == 1 && section == 0{
                sidemenuVar = 2
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ProductInventoryVC") as! ProductInventoryVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 2 && section == 0 {
                sidemenuVar = 3
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ProductTagVC") as! ProductTagVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 3 && section == 0 {
                sidemenuVar = 4
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ProductOptionsVC") as! ProductOptionsVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 4 && section == 0 {
                sidemenuVar = 5
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "TaxCategoriesVC") as! TaxCategoriesVC
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
            else if row == 5 && section == 0 {
                sidemenuVar = 6
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "RequestsVC") as! RequestsVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            //            else if row == 6 && section == 0 {
            //
            //            }
            else if row == 0 && section == 1 {
                sidemenuVar = 7
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ShippingProfileVC") as! ShippingProfileVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 0 && section == 2 {
                sidemenuVar = 8
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "OrdersVC") as! OrdersVC
                    // let vc = stry.instantiateViewController(withIdentifier:  "MyOrdersVC") as! MyOrdersVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 1 && section == 2 {
                sidemenuVar = 9
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "CancellationRequestsVC") as! CancellationRequestsVC
                    //                    let vc = stry.instantiateViewController(withIdentifier:  "MyOrdersVC") as! MyOrdersVC
                    //                    vc.ordersType = .canceled
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 2 && section == 2 {
                sidemenuVar = 10
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ReturnRequestVC") as! ReturnRequestVC
                    //                    let vc = stry.instantiateViewController(withIdentifier:  "MyOrdersVC") as! MyOrdersVC
                    //                    vc.ordersType = .returns
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 0 && section == 3 {
                sidemenuVar = 11
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "SpecialOffersVC") as! SpecialOffersVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 1 && section == 3 {
                sidemenuVar = 12
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "VolumeDiscountVC") as! VolumeDiscountVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 2 && section == 3 {
                sidemenuVar = 13
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "SimilarProductVC") as! SimilarProductVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 0 && section == 4 {
                sidemenuVar = 14
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "SaleReportVC") as! SaleReportVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            //qdas
            else if row == 1 && section == 4 {
                sidemenuVar = 15
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ProductPerformanceReportVC") as! ProductPerformanceReportVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 2 && section == 4 {
                sidemenuVar = 16
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ProductInventoryReportVC") as! ProductInventoryReportVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 0 && section == 5 {
                sidemenuVar = 17
                removeMenu {
                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "FriendRequestVC") as! FriendRequestVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }else if row == 1 && section == 5 {
                sidemenuVar = 17
                removeMenu {
                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "ChangeAccountVC") as! ChangeAccountVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }else if row == 2 && section == 5 {
                sidemenuVar = 17
                removeMenu {
                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "BlockUserListVC") as! BlockUserListVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 3 && section == 5 {
                sidemenuVar = 17
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "MyAccountProfileVC") as! MyAccountProfileVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 4 && section == 5 {
                sidemenuVar = 18
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "MoreUserVC") as! MoreUserVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 5 && section == 5 {
                sidemenuVar = 19
                removeMenu {
                    
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
                    vc.varCount = 5
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 6 && section == 5 {
                sidemenuVar = 20
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "MessagesAndStoryProfileVC") as! MessagesAndStoryProfileVC
                    self.tabBarController?.selectedIndex = 1
                    vc.hidesBottomBarWhenPushed = false
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 7 && section == 5 {
                sidemenuVar = 21
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "MyCreditsAndBalanceVC") as! MyCreditsAndBalanceVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            } else if row == 8 && section == 5 {
                sidemenuVar = 22
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
                    vc.isFrom = .settings
                    vc.hidesBottomBarWhenPushed = false
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 9 && section == 5 {
                sidemenuVar = 23
                removeMenu {
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "UpdateCredentialsVC") as! UpdateCredentialsVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }else if row == 10 && section == 5 {
                removeMenu {
                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier: "ResetPasswordVC") as! ResetPasswordVC
                    vc.hidesBottomBarWhenPushed = false
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
        }
        
        //MARK: - Personal side
        else {
            //            if row == 0 && section == 0 {
            //                removeMenu {
            //                    let stry = UIStoryboard(name: "Main", bundle: nil)
            //                   // let vc = stry.instantiateViewController(withIdentifier:  "OrdersVC") as! OrdersVC
            //                    let vc = stry.instantiateViewController(withIdentifier:  "MyOrdersVC") as! MyOrdersVC
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 1 && section == 0 {
            //                removeMenu {
            //                    let stry = UIStoryboard(name: "Main", bundle: nil)
            //                 //   let vc = stry.instantiateViewController(withIdentifier:  "CancellationRequestsVC") as! CancellationRequestsVC
            //                   let vc = stry.instantiateViewController(withIdentifier:  "MyOrdersVC") as! MyOrdersVC
            //                    vc.ordersType = .canceled
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 2 && section == 0 {
            //                removeMenu {
            //                    let stry = UIStoryboard(name: "Main", bundle: nil)
            //                   // let vc = stry.instantiateViewController(withIdentifier:  "ReturnRequestVC") as! ReturnRequestVC
            //                    let vc = stry.instantiateViewController(withIdentifier:  "MyOrdersVC") as! MyOrdersVC
            //                    vc.ordersType = .returns
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 3 && section == 0 {
            //                removeMenu {
            //                    let cell = self.menuTableView.dequeueReusableCell(withIdentifier: "SideMenuTVC") as! SideMenuTVC
            //                    cell.lblSideNames.textColor = UIColor(named: "appColor")
            //                    let vc = self.storyboard?.instantiateViewController(withIdentifier:  "ReturnRequestVC") as! ReturnRequestVC
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 0 && section == 1 {
            //                removeMenu {
            //
            //                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            //                    let vc = storyBoard.instantiateViewController(withIdentifier:  "ShareProductListVC") as! ShareProductListVC
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 0 && section == 2 {
            //                removeMenu {
            //                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            //                    let vc = storyBoard.instantiateViewController(withIdentifier:  "SelectCatVC") as! SelectCatVC
            //                    vc.isMenuBtn = true
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 1 && section == 2 {
            //                removeMenu {
            //                    let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            //                    let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
            //                    redViewController.selectedIndex = 1
            //                    explorePopup = false
            //                    let nav = UINavigationController.init(rootViewController: redViewController)
            //                    nav.isNavigationBarHidden = true
            //                    UIApplication.shared.windows.first?.rootViewController = nav
            //                }
            //            }
            //            else if row == 2 && section == 2 {
            //                removeMenu {
            //                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            //                    let vc = storyBoard.instantiateViewController(withIdentifier:  "MyCreditsAndBalanceVC") as! MyCreditsAndBalanceVC
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 3 && section == 2 {
            //                removeMenu {
            //
            //                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            //                    let vc = storyBoard.instantiateViewController(withIdentifier:  "CreditCardVC") as! CreditCardVC
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            //            else if row == 4 && section == 2 {
            //                removeMenu {
            //
            //                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            //                    let vc = storyBoard.instantiateViewController(withIdentifier:  "WishListPersonalVC") as! WishListPersonalVC
            //                    vc.isSideMenu = true
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            // else
            if row == 0 && section == 0 {
                removeMenu {
                    
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
                    vc.varCount = 1
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 1 && section == 0 {
                removeMenu {
                    
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
                    vc.varCount = 2
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 2 && section == 0 {
                removeMenu {
                    
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
                    vc.varCount = 3
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 3 && section == 0 {
                removeMenu {
                    
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier:  "TermsAndPoliciesVC") as! TermsAndPoliciesVC
                    vc.varCount = 5
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            else if row == 0 && section == 1 {
                sidemenuVar = 17
                removeMenu {
                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "FriendRequestVC") as! FriendRequestVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            //            else if row == 1 && section == 1 {
            //                sidemenuVar = 17
            //                removeMenu {
            //                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            //                    let vc = stry.instantiateViewController(withIdentifier:  "ChangeAccountVC") as! ChangeAccountVC
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            else if row == 1 && section == 1 {
                sidemenuVar = 17
                removeMenu {
                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier:  "BlockUserListVC") as! BlockUserListVC
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
            
            //            else if row == 3 && section == 1 {
            //                removeMenu {
            //
            //                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            //                    let vc = storyBoard.instantiateViewController(withIdentifier:  "ManageAddressVC") as! ManageAddressVC
            //                    //vc.varCount = 1
            //                    self.navigationController?.pushViewController(vc, animated: false)
            //                }
            //            }
            else if row == 2 && section == 1 {
                removeMenu {
                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier:  "SelectLanguageVC") as! SelectLanguageVC
                    vc.isFrom = .settings
                    vc.hidesBottomBarWhenPushed = false
                    self.navigationController?.pushViewController(vc, animated: false)
                }
                
            }
//            else if row == 3 && section == 1 {
//                removeMenu {
//                    
//                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier: "UpdateCredentialsVC") as! UpdateCredentialsVC
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            } else if row == 4 && section == 1 {
//                removeMenu {
//                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//                    let vc = storyBoard.instantiateViewController(withIdentifier: "ResetPasswordVC") as! ResetPasswordVC
//                    vc.hidesBottomBarWhenPushed = false
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
        }
    }
    
    func presentAnimation() {
        let transition = CATransition()
        transition.duration = 0.6
        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        transition.type = .fade
        transition.subtype = .fromLeft
        self.view.window?.layer.add(transition, forKey: kCATransition)
    }
    
    @objc func slideInView() {
        showSellerMenu()
    }
    
}




//MARK: - EXTENSION TABBAR CONTROLLER DELEGATE
extension TabBarVC: UITabBarControllerDelegate {
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        guard let tabBarItems = tabBar.items else { return }
        
        if let index = viewControllers?.firstIndex(of: viewController) {
            animateTabBarItem(tabBarItems[index])
        }
    }
    
}



