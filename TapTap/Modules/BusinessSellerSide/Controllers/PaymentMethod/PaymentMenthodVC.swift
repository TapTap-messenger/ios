//
//  PaymentMenthodVC.swift
//  TapTap
//
//  Created by cqlios12 on 13/12/23.
//

import UIKit

var imageCredit = UIImage(named:"circle_ic")!
var imageWallet = UIImage(named:"ic_circlefill")!

class PaymentMenthodVC:UIViewController {
    
    @IBOutlet weak var creditBtn: UIButton!
    @IBOutlet weak var walletBtn: UIButton!
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var walletlbl: UILabel!
    @IBOutlet weak var amountlbl: UILabel!
    @IBOutlet weak var cvvTF: UITextField!
    
    var isWallet = 1
    lazy  var viewModel = AtmCardViewModel()
    var orderModel = CartItemsViewModel()
  
    var model:ATMCardListModelBody?
    var subprice = 0.0
    var addressID = 0
    var cardID = 0
    var walletPrice = 0
    
    override func viewDidLoad(){
        super.viewDidLoad()
        
        cvvTF.isSecureTextEntry = true
        cvvTF.keyboardType = .numberPad
        amountlbl.text = "$\(subprice)"
        
        collVw.delegate = self
        collVw.dataSource = self
        
        creditBtn.setImage(imageWallet, for: .normal)
        walletBtn.setImage(imageCredit, for: .normal)
        
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setCardList()
    }
    
    func setCardList(){
        viewModel.cardListApi { data in
            self.model?.cards?.removeAll()
            self.model = data
            self.cardID = data?.cards?.first?.id ?? 0
            self.walletlbl.text = "$"+String(data?.walletAmount ?? 0)
            let card = Card()
            self.model?.cards?.insert(card, at: 0)
            self.collVw.reloadData()
        }
    }
    
    //MARK: payment
    @IBAction func paymentClick(_ sender: Any){
        if isWallet == 1{
            let cvv = cvvTF.text?.trimmingCharacters(in:.whitespaces) ?? ""
            if cvv.isBlank{
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyCvv.rawValue, comment: ""))
            }else if cardID == 0 {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCardID.rawValue, comment:""))
            } else{
                orderModel.placeOrderAPI(addressid: addressID, amount: subprice, cardId: cardID, cvv: Int(cvv) ?? 0, deliverySlot: 1, paymentMode: 1){
                   // CommonUtilities.shared.showAlert(message:RegexMessage.orderPlaceSuccess.rawValue,isSuccess:.success)
                    let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                    let vc = stry.instantiateViewController(withIdentifier: "PaymentSuccessPopupVC") as! PaymentSuccessPopupVC
                    vc.modalPresentationStyle = .overCurrentContext
                    vc.callBack = {
                        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                        let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                        redViewController.selectedIndex = 1
                        explorePopup = false
                        let nav = UINavigationController.init(rootViewController: redViewController)
                        nav.isNavigationBarHidden = true
                        UIApplication.shared.windows.first?.rootViewController = nav
                    }
                    self.present(vc, animated: true)
                    
                }
            }
        }else{
            orderModel.placeOrderAPI(addressid: addressID, amount: subprice, cardId: 0, cvv: 0, deliverySlot: 1, paymentMode: 2) {
              //  CommonUtilities.shared.showAlert(message:RegexMessage.orderPlaceSuccess.rawValue,isSuccess:.success)
                let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
                let vc = stry.instantiateViewController(withIdentifier: "PaymentSuccessPopupVC") as! PaymentSuccessPopupVC
                vc.modalPresentationStyle = .overCurrentContext
                vc.callBack = {
                    let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                    let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    redViewController.selectedIndex = 1
                    explorePopup = false
                    let nav = UINavigationController.init(rootViewController: redViewController)
                    nav.isNavigationBarHidden = true
                    UIApplication.shared.windows.first?.rootViewController = nav
                }
                self.present(vc, animated: true)
            }
        }
    }
    
    @IBAction func creditBtnClick(_ sender: Any){
        isWallet = 1
        creditBtn.setImage(imageWallet, for: .normal)
        walletBtn.setImage(imageCredit, for: .normal)
    }
    
    @IBAction func walletBtnClick(_ sender: Any){
        isWallet = 2
        creditBtn.setImage(imageCredit, for: .normal)
        walletBtn.setImage(imageWallet, for: .normal)
    }
    
}

//  MARK: - EXTENSION
extension PaymentMenthodVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (model?.cards?.count ?? 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PaymentCVC", for: indexPath) as! PaymentCVC
        
        let data = model?.cards?[indexPath.row]
        
        if indexPath.row == 0 {
            cell.backView.isHidden = true
            cell.dotttedView.isHidden = false
        }else{
            cell.backView.isHidden = false
            cell.dotttedView.isHidden = true
        }
        let suffix = data?.cardNumber?.suffix(4).description ?? ""
        cell.lblCardNumber.text = "**** **** **** \(suffix)"
        let year = data?.year ?? 0
        let month = data?.month ?? 0
        cell.lblExpiryDate.text = "\(month)/\(year)"
        cell.lblName.text =  "Card Number"
        
       
        if cardID == data?.id ?? 0 {
            cell.imgTick.isHidden = false
        }else{
            cell.imgTick.isHidden = true
        }
        
        cell.btnDel.tag = indexPath.row
        cell.btnDel.addTarget(self, action: #selector(delBtn), for: .touchUpInside)
        return cell
    }
    
    
    @objc func delBtn(sender:UIButton) {
        if let cardId = model?.cards?[sender.tag].id {
            CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this card?", comment: "")) { yesss in
                self.viewModel.deleteCardAPI(id: cardId) {
                    self.model?.cards?.remove(at: sender.tag)
                    self.cardID = 0
                    self.collVw.reloadData()
                }
            } CancelMove: { nooo in
                print("Cancel tapped")
            }
        }
        
        

    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.size.width/1.7 - 10, height: 280)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = storyBoard.instantiateViewController(identifier:"AddNewCardPersonalVC") as! AddNewCardPersonalVC
            self.navigationController?.pushViewController(vc, animated: false)
        } else {
            self.cardID = model?.cards?[indexPath.row].id ?? 0
            print(cardID)
            self.collVw.reloadData()
        }
    }
    
}


class PaymentCVC: UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var btnDel:UIButton!
    @IBOutlet weak var miniview: UIView!
    @IBOutlet weak var imgCard:UIImageView!
    @IBOutlet weak var imgTick:UIImageView!
    @IBOutlet weak var lblName:UILabel!
    @IBOutlet weak var lblCardNumber:UILabel!
    @IBOutlet weak var lblExpiryDate:UILabel!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var dotttedView: UIView!
    
}


