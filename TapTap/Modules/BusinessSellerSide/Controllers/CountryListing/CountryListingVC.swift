//
//  CountryListingVC.swift
//  TapTap
//
//  Created by cqlm2 on 19/06/24.
//

import UIKit

class CountryListingVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
     var countriesList : [String] = []
    var selectedCountry : String?
    var callBack: ((_ countryName: String)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblVw.delegate = self
        tblVw.dataSource = self
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
}
extension CountryListingVC :  UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        countriesList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "CountryListingTVC", for: indexPath) as? CountryListingTVC else { return UITableViewCell() }
        cell.countryNameLbl.text = countriesList[indexPath.row]
        cell.checkBtn.isUserInteractionEnabled = false
        cell.checkBtn.isSelected = (countriesList[indexPath.row].contains(selectedCountry ?? "")) ? true : false
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedCountry = countriesList[indexPath.row]
        tableView.reloadData()
        self.dismiss(animated: true) {
            self.callBack?(self.countriesList[indexPath.row])
        }
    }
    
}
