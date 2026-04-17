//
//  CountryVC.swift
//  TapTap
//
//  Created by CQL on 13/10/23.
//

import UIKit
import SkeletonView

class CountryVC: UIViewController {
    
    // MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet var rootView: UIView!
    @IBOutlet weak var tfSearch: UISearchBar!
    
    // MARK: - VARIABLES
    private var viewModel = GetCountriesViewModel()
    private var listData = [CountriesModelBody]()
    private var isAnimation = true
    private var filteredData =  [CountriesModelBody]()
    var callBack : ((_ name: [String],_ code :String)->())?
    var zone: String?
    var selectedCountries : [String] = []
    // MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        tfSearch.searchTextField.clearButtonMode = .never
        setup()
    }
    
    // MARK: - FUNCTION
    private func setup() {
        tfSearch.delegate = self
        getData()
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
         if touches.first?.view == self.view {
             self.dismiss(animated: true, completion: nil)
         }
     }
    
    
}

//MARK: - TBL DELEGATE DATASOURCE
extension CountryVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 10
        }
        else {
            return listData.count
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tblView.dequeueReusableCell(withIdentifier: "CountryTVC") as! CountryTVC
        
        //SET ANIMATION
        if isAnimation {
            rootView.isUserInteractionEnabled = false
            cell.lbl.showAnimatedGradientSkeleton()
            cell.backView.showAnimatedGradientSkeleton()
        }
        else {
            rootView.isUserInteractionEnabled = true
            cell.lbl.hideSkeleton()
            cell.backView.hideSkeleton()
            //SET DATA
            cell.btnCheckBox.isUserInteractionEnabled = false
            let data = listData[indexPath.row]
            cell.btnCheckBox.isSelected = self.selectedCountries.contains(data.country ?? "") ? true : false
            if let countrys = data.country {
                cell.lbl.text = countrys
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if self.selectedCountries.contains(listData[indexPath.row].country ?? "") {
            self.selectedCountries = self.selectedCountries.filter({$0 != (listData[indexPath.row].country)})
        }else {
            self.selectedCountries.append(listData[indexPath.row].country ?? "")
        }
        self.tblView.reloadData()
        self.dismiss(animated: true) {
            self.callBack?((self.selectedCountries),(self.listData[indexPath.row].code ?? ""))
        }
    }
}

// MARK: - API'S
extension CountryVC {
    private func getData() {
        tblView.delegate = self
        tblView.dataSource = self
        viewModel.getCountriesApi(zone:zone ?? "Asia") { data in
            self.isAnimation = false
            if let data = data {
                self.filteredData = data
                self.listData = data
                self.tblView.reloadData()
            }
        }
    }
}

//search
extension CountryVC: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if let searchBartext = searchBar.text,
           let textRange = Range(range, in: searchBartext) {
            let updatedText = searchBartext.replacingCharacters(in: textRange,with: text)
            let trimmedString = updatedText.trimmingCharacters(in: .whitespaces)
            if trimmedString == "" {
                listData = filteredData
            } else {
                self.listData = self.filteredData.filter({ val in
                    val.country?.lowercased().contains(trimmedString.lowercased()) as? Bool ?? false
                })
            }
            self.tblView.reloadData()
        }
        return true
    }

    
}


//MARK: - TABLEVIEW CELL
class CountryTVC: UITableViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var btnCheckBox: UIButton!
    //MARK: - LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}

//-----------------------------------------------------------------------------------------------------------------------------------------

