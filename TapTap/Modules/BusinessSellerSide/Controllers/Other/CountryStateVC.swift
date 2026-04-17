//
//  CountryStateVC.swift
//  TapTap
//
//  Created by CQL on 13/10/23.
//

import UIKit

class CountryStateVC: UIViewController {
    
    //MARK: - OUTLETS
    //@IBOutlet weak var tfSearch: UISearchBar!
    @IBOutlet weak var tblView: UITableView!
    
    //MARK: - VARIABLES
    var countryCode = [String]()
    private var filteredData =  [String]()
    var callBackState : ((String)->())?
    let str = "All"

    
    // MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        countryCode.insert(str, at: 0)
        setup()
    }
    
    private func setup(){
        //tfSearch.delegate = self
        tblView.delegate = self
        tblView.dataSource = self
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
         if touches.first?.view == self.view {
             // Convert the array to a comma-separated string
             let commaSeparatedString = filteredData.joined(separator: ",")
             callBackState?(commaSeparatedString)
             self.dismiss(animated: true, completion: nil)
         }
     }
}

//MARK: - TBL DATASOURCE DALEGATE
extension CountryStateVC: UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return countryCode.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tblView.dequeueReusableCell(withIdentifier: "CountryStateTVC") as! CountryStateTVC
        
        if traitCollection.userInterfaceStyle == .dark {
            cell.img.tintColor = .white
        } else {
            cell.img.tintColor = .black
        }
        
        // Set the data
        let data =  countryCode[indexPath.row]
        cell.lbl.text = data
        
        // Check if the data is contained in filteredData
        if filteredData.contains(data) {
            // Set a different image for the row
            cell.img.image = UIImage(named: "sss")
        }
        else {
            cell.img.image = nil
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedCountry = countryCode[indexPath.row]
        
        if let index = filteredData.firstIndex(of: selectedCountry) {
            filteredData.remove(at: index)
        } else {
            filteredData.append(selectedCountry)
        }
        
        if filteredData.contains("All") {
            filteredData = countryCode
            let commaSeparatedString = filteredData.joined(separator: ",")
            self.dismiss(animated: true){
                self.callBackState?(commaSeparatedString)
            }
        }
        
        tblView.reloadData()
    }
}

//MARK: - TABLEVIEW CELL
class CountryStateTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var img: UIImageView!
    
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
