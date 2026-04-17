//
//  DeliveryOptionVC.swift
//  TapTap
//
//  Created by CQL on 29/08/23.
//

import UIKit

class DeliveryOptionVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    
    //MARK: - VAIABLES
    private var viewModel = TopUserTopSeller()
    private var listData = [DeliveryOptionModelBody]()
    private var indexSelected = -1
    private var indexID = Int()
     var vendorID = Int()
    private var countryName = String()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpData()
    }
    
    func getCountryNameInEnglish(for regionCode: String) -> String? {
        let englishLocale = Locale(identifier: "en")
        return englishLocale.localizedString(forRegionCode: regionCode)
    }
    
    
    
    private func setUpData(){
        if let countryCode = Locale.current.regionCode {
            if let countryName = getCountryNameInEnglish(for: countryCode) {
                print("Country name in English: \(countryName)")
                self.countryName = countryName
                apiCall(id: self.countryName)
            } else {
                print("Country name not found for code: \(countryCode)")
            }
        }

        
    }
    
    //MARK: - ACTION
    @IBAction func BtnContinueAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

//MARK: - TBL DELEGATE DATASOURCE
extension DeliveryOptionVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tblView.dequeueReusableCell(withIdentifier: "DeliveryOptionTVC") as! DeliveryOptionTVC
        
        //Set data on tableview
        if let listNames = self.listData[indexPath.row].option  {
            self.translateText(text: listNames, lable: cell.lblName)
            //cell.lblName.text = listNames
        }
        
        //set click color
        if indexSelected == indexPath.row {
            //selected image
            cell.btn.setImage(UIImage(named: "Ellipse 164"), for: .normal)
            indexID =  self.listData[indexSelected].id ?? 0}
        else
        {
            cell.btn.setImage(UIImage(named: "Ellipse 161"), for: .normal)
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        indexSelected = indexPath.row
        tabBarController?.selectedIndex = 2
    }
}

//MARK: - API'S
extension DeliveryOptionVC {
    private func apiCall(id:String){
        tblView.delegate = self
        tblView.dataSource = self
        viewModel.deliveryOptionListApi(country: id,vendorId: vendorID) { data in
            self.listData = data ??  [DeliveryOptionModelBody]()
            if data?.count == 0 {
                self.tblView.setNoDataMessage("No options found", txtColor: .white)
            }else {
                self.tblView.backgroundView = nil
            }
            
            
            self.tblView.reloadData()
        }
    }
    private func translateText(text: String, lable: UILabel){
        TranslationService.shared.translateText(textToTranslate: text) { translatedTxt, error in
            DispatchQueue.main.async {
                if error == nil {
                    lable.text = translatedTxt
                }else {
                    lable.text = text
                }
            }
        }
    }
    
}
