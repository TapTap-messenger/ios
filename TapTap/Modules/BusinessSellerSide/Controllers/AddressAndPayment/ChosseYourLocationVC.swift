//
//  ChosseYourLocationVC.swift
//  TapTap
//
//  Created by cql136 on 05/08/22.
//

import UIKit

class ChosseYourLocationVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var cardTableView: UITableView!
    
    //MARK: - VARIABLES
    var indexx = Int()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        cardTableView.delegate  = self
        cardTableView.dataSource = self
    }
    
    //MARK: - ACTION
    @IBAction func btnContinue(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "DeliveryOptionsVC") as! DeliveryOptionsVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func pop(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func BtnAddress(_ sender: UIButton) {
    }
    @IBAction func btnDeliveryOption(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "DeliveryOptionsVC") as! DeliveryOptionsVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnPay(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "PaymentCardVC") as! PaymentCardVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnAddNewAddress(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "AddNewAddressVC") as! AddNewAddressVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

//MARK: - TABVLEVIEW DELEGATE DATASOURCE
extension ChosseYourLocationVC: UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = cardTableView.dequeueReusableCell(withIdentifier: "ChosseYourLocationTVC") as! ChosseYourLocationTVC
        
        if indexPath.row == indexx {
            cell.btnYellowTick.setImage(UIImage(named: "Ellipse 164"), for: .normal)
        } else {
            cell.btnYellowTick.setImage(UIImage(named: "Group 963"), for: .normal)
            
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.indexx = indexPath.row
        self.cardTableView.reloadData()
    }
}

//MARK: - API'S
extension ChosseYourLocationVC {
    
}
