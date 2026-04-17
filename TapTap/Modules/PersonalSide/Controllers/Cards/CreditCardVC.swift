//
//  CreditCardVC.swift
//  TapTap
//
//  Created by cql136 on 22/08/22.
//

import UIKit

class CreditCardVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet weak var btnSideMenu : UIButton!
    
    //MARK: - VAIABLES
    private var viewModel = AtmCardViewModel()
    private var listData = ATMCardListModelBody()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
       
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setup()
    }
    //MARK: - FUNCTION
    private func setup(){
        getCardsApiCall()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnAddNewCard(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(identifier: "AddNewCardPersonalVC") as! AddNewCardPersonalVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnSideMenu(_ sender: Any) {
//        self.navigationController?.popViewController(animated: false)
        showSellerMenu()
    }
}

//MARK: - TABLEVIEW CELL
class CreditCardTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblCardExpiry: UILabel!
    @IBOutlet weak var cardNumberLbl: UILabel!
    @IBOutlet weak var cardImg: UIImageView!
    @IBOutlet weak var lblCardName: UILabel!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension CreditCardVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.cards?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CreditCardTVC") as! CreditCardTVC
        //--- set list data
        if let cardName = listData.cards?[indexPath.row].name {
            cell.lblCardName.text = cardName
        }
        if let cardNumber = listData.cards?[indexPath.row].cardNumber {
            cell.cardNumberLbl.text = cardNumber
        }
        if let cardExpired = listData.cards?[indexPath.row].year {
            cell.lblCardExpiry.text = String(cardExpired)
        }
        return cell
    }
}

//MARK: - API'S
extension CreditCardVC {
    private func getCardsApiCall(){
        viewModel.cardListApi { data in
            self.listData = data ?? ATMCardListModelBody()
            if data?.cards?.count == 0 {
                self.tblView.setNoDataMessage("No card found", txtColor: .white)
            }else {
                self.tblView.backgroundView = nil
            }
            self.tblView.reloadData()
        }
    }
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
          } else {
              btnSideMenu.tintColor = .black
          }
      }
      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              btnSideMenu.tintColor = .white
          } else {
              btnSideMenu.tintColor = .black
          }
      }
}
