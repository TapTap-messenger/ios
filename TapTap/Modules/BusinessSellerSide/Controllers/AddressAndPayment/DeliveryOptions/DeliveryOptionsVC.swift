//
//  DeliveryOptionsVC.swift
//  TapTap
//
//  Created by cql136 on 05/08/22.
//

import UIKit

class DeliveryOptionsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var deliveryOptionsTableView: UITableView!
    
    //MARK: - VARIABLES
    var indexx = Int()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        deliveryOptionsTableView.delegate = self
        deliveryOptionsTableView.dataSource = self
    }
    
    //MARK: - ACTION
    @IBAction func btnContinue(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "PaymentCardVC") as! PaymentCardVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func pop(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func BtnAddress(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnDeliveryOption(_ sender: Any) {
    }
    
    @IBAction func btnPay(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "PaymentCardVC") as! PaymentCardVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: - TABLEVIEW DELEGATE DATASOURCE
extension DeliveryOptionsVC : UITableViewDelegate,UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = deliveryOptionsTableView.dequeueReusableCell(withIdentifier: "DeliveryOptionsTVC") as! DeliveryOptionsTVC
        if indexPath.row == indexx {
            cell.selectedBtn.setImage(UIImage(named: "Ellipse 164"), for: .normal)
        } else {
            cell.selectedBtn.setImage(UIImage(named: "Group 963"), for: .normal)
        }
        return cell
    }
  
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.indexx = indexPath.row
        self.deliveryOptionsTableView.reloadData()
    }
}
