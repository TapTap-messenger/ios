//
//  SelectLanguageVC.swift
//  TapTap
//
//  Created by CQL on 28/11/23.
//

import UIKit
import IQKeyboardManagerSwift

class SelectLanguageVC: UIViewController {
    
    enum IsFrom {
        case signUp
        case settings
    }
    
    struct Language {
        let name: String
        let code: String
        let flag: String
        init(name: String, code: String,flag: String) {
            self.name = name
            self.code = code
            self.flag = flag
        }
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var backBtn : UIButton!
    @IBOutlet weak var continueBtn: UIButton!
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var infoLbl: UILabel!
    //MARK: - VARIABLES
    var selectedIndex = -1
    var isFrom : IsFrom = .signUp
    let languages: [Language] = [
        Language(name: "English", code: "en", flag: "🇺🇸"),
        Language(name: "Bulgarian", code: "bg", flag: "🇧🇬"),
        // Language(name: "Chinese", code: "zh-Hans", flag: "🇨🇳"),
        Language(name: "Czech", code: "cs", flag: "🇨🇿"),
        Language(name: "Danish", code: "da", flag: "🇩🇰"),
        Language(name: "German", code: "de", flag: "🇩🇪"),
        Language(name: "Finlandic", code: "fi", flag: "🇫🇮"),
        Language(name: "French", code: "fr", flag: "🇫🇷"),
        Language(name: "Hindi", code: "hi", flag: "🇮🇳"),
        Language(name: "Hungarian", code: "hu", flag: "🇭🇺"),
        Language(name: "Italian", code: "it", flag: "🇮🇹"),
        Language(name: "Dutch", code: "nl", flag: "🇳🇱"),
        Language(name: "Greek", code: "el", flag: "🇬🇷"),
        Language(name: "Indonesian", code: "id", flag: "🇮🇩"),
        Language(name: "Japanese", code: "ja", flag: "🇯🇵"),
        Language(name: "Korean", code: "ko", flag: "🇰🇷"),
        Language(name: "Norwegian", code: "nb-NO", flag: "🇳🇴"),
        Language(name: "Polish", code: "pl", flag: "🇵🇱"),
        Language(name: "Portuguese", code: "pt-BR", flag: "🇧🇷"),
        Language(name: "Romanian", code: "ro", flag: "🇷🇴"),
        Language(name: "Russian", code: "ru", flag: "🇷🇺"),
        Language(name: "Slovak", code: "sk", flag: "🇸🇰"),
        Language(name: "Slovenian", code: "sl", flag: "🇸🇮"),
        Language(name: "Spanish", code: "es", flag: "🇪🇸"),
        Language(name: "Swedish", code: "sv", flag: "🇸🇪"),
        Language(name: "Turkish", code: "tr", flag: "🇹🇷"),
        Language(name: "Lettisch", code: "lv", flag: "🇱🇻"),
        Language(name: "Yoruba", code: "yo", flag: "🇳🇬")
    ]
    
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    //MARK: - FUNCTION
    private func setupUI() {
        backBtn.isHidden = isFrom == .signUp ? true : false
        if isFrom == .settings { infoLbl.text = "" }
        if let selectedLan = UserDefaults.standard.value(forKey:"LangName") as? String {
            if let row = languages.firstIndex(where: {$0.name == selectedLan}) {
                self.selectedIndex = row
                self.tblVw.reloadData()
                let index = IndexPath(row: row, section: 0)
                self.tblVw.scrollToRow(at: index, at: .middle, animated: true)
            }
        }
    }
    
    
    //MARK: - ACTION
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnContinueActino(_ sender: UIButton) {
        if isFrom == .signUp {
            let vc = storyboard?.instantiateViewController(withIdentifier: "SignUpTypeSelectionVC") as! SignUpTypeSelectionVC
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            showSellerMenu()
        }
    }
    
    private func setupLanguage(index: Int) {
        let selectedValue = languages[index]
        UserDefaults.standard.set(selectedValue.name, forKey: "LangName")
        Bundle.setLanguage(selectedValue.code)
        Bundle.setLanguage(lang: selectedValue.code)
        if selectedValue.code == "zh-Hans" {
            LanguageManager.setAppleLanguage(to:"zh")
        } else if selectedValue.code == "nb-NO" {
            LanguageManager.setAppleLanguage(to:"no")
        } else if selectedValue.code == "pt-BR"{
            LanguageManager.setAppleLanguage(to:"pt")
        } else {
            LanguageManager.setAppleLanguage(to:selectedValue.code)
        }
        
        IQKeyboardManager.shared.toolbarDoneBarButtonItemText = NSLocalizedString("Done", comment: "")
        
        if isFrom == .signUp {
            selectTypeInt = 1
            selectType = "personal"
            
            let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
            let vc = storyboard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.viewControllers = [vc] //tabVC,
            navigationController.isNavigationBarHidden = true
            UIApplication.shared.windows.first?.rootViewController = navigationController
            UIView.transition(with: self.view, duration: 0.5, options: .transitionCrossDissolve, animations: {}, completion: nil)
            
        } else {
            
            rootPush(Index: 1, explorePopupValue: false)
        }
    }
    
}




extension SelectLanguageVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return languages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "SelectLanguageTVC", for: indexPath) as? SelectLanguageTVC else { return UITableViewCell() }
        cell.countryNameLbl.text = languages[indexPath.row].name
        cell.flagLbl.text = languages[indexPath.row].flag
        cell.bgVw.layer.borderWidth = self.selectedIndex == indexPath.row ? 0 : 1
        cell.bgVw.layer.borderColor = UIColor.systemGray2.cgColor
        cell.bgVw.backgroundColor =  self.selectedIndex == indexPath.row ? AppColors.yellowNew.value : .black
        cell.countryNameLbl.textColor = self.selectedIndex == indexPath.row ? .black : AppColors.whiteColor.value
        cell.radioImg.image = self.selectedIndex == indexPath.row ? UIImage(named: "Ellipse 165") : UIImage(named: "Ellipse 162")
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.selectedIndex = indexPath.row
        tableView.reloadData()
        self.setupLanguage(index: indexPath.row)
    }
    
}



