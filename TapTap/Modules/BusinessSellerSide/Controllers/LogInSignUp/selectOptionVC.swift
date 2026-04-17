//
//  selectOptionVC.swift
//  TapTap
//
//  Created by cql199 on 18/07/22.
//

import UIKit
var selectTypeInt = 1
var selectType = "personal"

class selectOptionVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var btnSeller: UIButton!
    @IBOutlet weak var btnPersonalUse: UIButton!
    @IBOutlet weak var btnContinue: UIButton!
    @IBOutlet weak var welcomeLbl: UILabel!
    @IBOutlet weak var accTypeLbl: UILabel!
    @IBOutlet weak var bussAccLbl: UILabel!
    @IBOutlet weak var sellYourProductLbl: UILabel!
    @IBOutlet weak var useOurLbl: UILabel!
    @IBOutlet weak var boosteYourLbl: UILabel!
    @IBOutlet weak var personalUseLbl: UILabel!
    @IBOutlet weak var chatSecuretyLbl: UILabel!
    @IBOutlet weak var earnMoneyLbl: UILabel!
    @IBOutlet weak var enjoyLbl: UILabel!
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.btnContinue.alpha = 0.5
        self.btnContinue.backgroundColor = .darkGray
        self.btnContinue.isUserInteractionEnabled = false
        self.btnContinue.addTextShadow()
        UserDefaults.standard.removeObject(forKey: "LangName")
        if let langCode = Locale.current.languageCode {
            let langCodeNew = langCode == "pt" ? "pt-BR" : langCode
            if let path = Bundle.main.path(forResource: langCodeNew, ofType: "lproj") {
                let bundle = Bundle(path: path)
                if let btnTitle = bundle?.localizedString(forKey: "CONTINUE", value: nil, table: nil){
                    btnContinue.setTitle(btnTitle, for: .normal)
                }
                if let welcome = bundle?.localizedString(forKey: "WELCOME!", value: nil, table: nil){
                    welcomeLbl.text = welcome
                }
                if let accType = bundle?.localizedString(forKey: "CHOOSE YOUR ACCOUNT TYPE:", value: nil, table: nil){
                    accTypeLbl.text = accType
                }
                if let bussAccount = bundle?.localizedString(forKey: "BUSINESS ACCOUNT", value: nil, table: nil){
                    bussAccLbl.text = bussAccount
                }
                if let sellYour = bundle?.localizedString(forKey: "•  Sell your products as a merchant", value: nil, table: nil){
                    sellYourProductLbl.text = sellYour
                }
                if let useOur = bundle?.localizedString(forKey: "•  Use our trusted service", value: nil, table: nil){
                    useOurLbl.text = useOur
                }
                if let boostYour = bundle?.localizedString(forKey: "•  Boost  your sales with our tools", value: nil, table: nil){
                    boosteYourLbl.text = boostYour
                }
                if let personalUse = bundle?.localizedString(forKey: "PERSONAL USE", value: nil, table: nil){
                    personalUseLbl.text = personalUse
                }
                if let chatSecurely = bundle?.localizedString(forKey: "•  Chat securely with friends and family", value: nil, table: nil){
                    chatSecuretyLbl.text = chatSecurely
                }
                if let earnMoney = bundle?.localizedString(forKey: "•  Earn money through our Share n Earn program", value: nil, table: nil){
                    earnMoneyLbl.text = earnMoney
                }
                if let enjoy = bundle?.localizedString(forKey: "•  Enjoy the full range of personal use features", value: nil, table: nil){
                    enjoyLbl.text = enjoy
                }
            }
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnPersonalUse(_ sender: UIButton) {
        selectType = "personal"
        selectTypeInt = 1
        self.btnSeller.isSelected = false
        self.btnPersonalUse.isSelected = true
        self.btnContinue.alpha = 1
        self.btnContinue.backgroundColor = AppColors.appColor.value
        self.btnContinue.isUserInteractionEnabled = true
    }
    
    @IBAction func btnSeller(_ sender: UIButton) {
        selectType = "seller"
        selectTypeInt = 3
        self.btnSeller.isSelected = true
        self.btnPersonalUse.isSelected = false
        self.btnContinue.alpha = 1
        self.btnContinue.backgroundColor = AppColors.appColor.value
        self.btnContinue.isUserInteractionEnabled = true
    }
    
    @IBAction func btnContinue(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

extension UIButton {
    func addTextShadow() {
        let shadow = NSShadow()
        shadow.shadowColor = UIColor.black
        shadow.shadowBlurRadius = 3.0
        shadow.shadowOffset = CGSize(width: 0.0, height: 1.0)
        let attributes: [NSAttributedString.Key: Any] = [
            .shadow: shadow,
            .foregroundColor: self.titleColor(for: .normal) as Any
        ]
        if let currentAttributedTitle = self.attributedTitle(for: .normal) {
            let attributedText = NSMutableAttributedString(attributedString: currentAttributedTitle)
            attributedText.addAttributes(attributes, range: NSRange(location: 0, length: attributedText.length))
            self.setAttributedTitle(attributedText, for: .normal)
        } else if let currentTitle = self.title(for: .normal) {
            let attributedText = NSMutableAttributedString(string: currentTitle, attributes: attributes)
            self.setAttributedTitle(attributedText, for: .normal)
        }
    }
}


