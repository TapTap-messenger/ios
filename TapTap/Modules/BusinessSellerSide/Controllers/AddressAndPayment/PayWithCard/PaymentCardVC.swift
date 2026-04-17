//
//  PaymentCardVC.swift
//  TapTap
//
//  Created by cql136 on 05/08/22.
//

import UIKit

class PaymentCardVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var cardTableView: UITableView!
    
    //MARK: - VARIBALES
    var cardArr = [ UIImage(named: "maestro") , UIImage(named: "visa (2)") ]
    var cardNameArr = ["MasterCard" , "Visa"]
    private var viewModel = AtmCardViewModel()
    private var listData = ATMCardListModelBody()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        getCardListApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func BtnAddress(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ChosseYourLocationVC") as! ChosseYourLocationVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnDeliveryOption(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func btnPay(_ sender: Any) {
        
    }
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func btnAddNewCard(_ sender: Any) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "AddCardVC") as! AddCardVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

//MARK: -TABLEVIEW DELEGATE DATASOURCE
extension PaymentCardVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.cards?.count ?? 0
    }
    
    //FUNCTION
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = cardTableView.dequeueReusableCell(withIdentifier: "PaymentCardTVC") as! PaymentCardTVC

        //cell.btnRemove.isHidden = true
        
        if let name = listData.cards?[indexPath.row].name {
            cell.lblCardName.text = name
        }
        if let cardNumber = listData.cards?[indexPath.row].cardNumber {
            cell.lblCardNumber.text = cardNumber
        }
        
        cell.cardImg.image = cardArr[indexPath.row]
        return cell
    }
}

//MARK: - API'S
extension PaymentCardVC {
    private func getCardListApiCall(){
        self.cardTableView.delegate = self
        self.cardTableView.dataSource = self
        viewModel.cardListApi { data in
            self.listData = data ?? ATMCardListModelBody()
        }
    }
}
