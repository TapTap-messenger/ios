//
//  MannualSwapCoinPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 05/05/25.
//

import UIKit

class MannualSwapCoinPopupVC: UIViewController {
    
    @IBOutlet weak var sgmntCntrl: UISegmentedControl!
    @IBOutlet weak var amountTF: NoPasteTextField!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var mainTitleLbl: UILabel!
    @IBOutlet weak var coinAmountLbl: UILabel!
    @IBOutlet weak var coinNameTitleLbl: UILabel!
    @IBOutlet weak var coinAmountInUSDLbl: UILabel!
    @IBOutlet weak var totpCodeTF: UITextField!
    
    enum SwapTypeEnum {
        case BNBtoIGSC
        case IGSCtoBNB
    }
    
    var currentBNBRate: Double? = 0.0
    var coinAmount: String? = ""
    var coinAmountInUSD: String? = ""
    var callBack: ((String,String)->())?
    var isCoin = true
    var swapType : SwapTypeEnum = .BNBtoIGSC
    
    override func viewDidLoad() {
        super.viewDidLoad()
        coinNameTitleLbl.text = swapType == .BNBtoIGSC ? "BNB" : "IGSC"
        mainTitleLbl.text = swapType == .BNBtoIGSC ? "Swap your BNB to IGSC now" : "Swap your IGSC to BNB now"
        titleLbl.text = swapType == .BNBtoIGSC ? "Enter BNB Amount" : "Enter IGSC Amount"
        amountTF.placeholder = swapType == .BNBtoIGSC ? "Enter BNB" : "Enter IGSC"
        coinAmountLbl.text = coinAmount
        coinAmountInUSDLbl.text = coinAmountInUSD
        sgmntCntrl.setTitle(swapType == .BNBtoIGSC ? "BNB" : "IGSC", forSegmentAt: 0)
        let font = UIFont(name: "SpaceGrotesk-Medium", size: 14) ?? UIFont.systemFont(ofSize: 14, weight: .medium)
        
        let normalAttribute: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.white]
        let selectedAttribute: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black]
        self.sgmntCntrl.layer.borderWidth = 1.0
        self.sgmntCntrl.layer.borderColor = UIColor.white.cgColor
        self.sgmntCntrl.setTitleTextAttributes(normalAttribute, for: .normal)
        self.sgmntCntrl.setTitleTextAttributes(selectedAttribute, for: .selected)
        amountTF.becomeFirstResponder()
        amountTF.delegate = self
    }
    
    
    
    @IBAction func segementAction(_ sender: UISegmentedControl) {
        print(sender.selectedSegmentIndex)
        self.amountTF.text = nil
        switch sender.selectedSegmentIndex {
        case 0 :
            titleLbl.text = swapType == .BNBtoIGSC ? "Enter BNB Amount" : "Enter IGSC Amount"
            amountTF.placeholder = swapType == .BNBtoIGSC ? "Enter BNB" : "Enter IGSC"
            isCoin = true
        case 1 :
            titleLbl.text = "Enter USD Amount"
            amountTF.placeholder = "Enter USD"
            isCoin = false
        default:
            break
        }
    }
    
    @IBAction func btnSwapAction(_ sender: UIButton){
        if amountTF.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
            CommonUtilities.shared.showAlert(message: "Please enter amount")
            return
        }
        
        if totpCodeTF.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
            CommonUtilities.shared.showAlert(message: "Please enter authenticator code")
            return
        }
        
        self.dismiss(animated: true) {
            if self.isCoin == true {
                let coin = Double(self.amountTF.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "0.0") ?? 0.0
                let formatted = formatCoinValue(coin)
                self.callBack?(formatted, self.totpCodeTF.text ?? "")
            } else {
                let coin = self.calculateCoinFromPrice(amount: Double(self.amountTF.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "0.0") ?? 0.0)
                let formatted = formatCoinValue(coin)
                self.callBack?(formatted, self.totpCodeTF.text ?? "")
            }
        }
    }
    
    @IBAction func btnPasteCode(_ sender: UIButton){
        if let text = UIPasteboard.general.string {
            self.totpCodeTF.text = text
        }
    }
    
    
    @IBAction func btnCancelAction(_ sender: UIButton){
        self.dismiss(animated: true)
    }
    
    private func calculateCoinFromPrice(amount: Double) -> Double {
        guard let rate = (self.currentBNBRate) else { return 0 }
        let coinVal = amount / rate
        return coinVal
    }
}

extension MannualSwapCoinPopupVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let normalizedString = string.replacingOccurrences(of: ",", with: ".")
        var currentText = textField.text ?? ""
        
        if let textRange = Range(range, in: currentText) {
            currentText = currentText.replacingCharacters(in: textRange, with: normalizedString)
        }
        
        let rawInput = currentText.replacingOccurrences(of: "$", with: "")
        
        
        // Block multiple dots
        if rawInput.filter({ $0 == "." }).count > 1 {
            return false
        }
        
        // Dot can't be first
        if rawInput.first == "." {
            return false
        }
        
        // Allow only digits and dot
        let allowedSet = CharacterSet(charactersIn: "0123456789.")
        if rawInput.rangeOfCharacter(from: allowedSet.inverted) != nil {
            return false
        }
        
        // Limit decimal digits based on `sendinUSD`
        if let dotIndex = rawInput.firstIndex(of: ".") {
            let decimalPart = rawInput[rawInput.index(after: dotIndex)...]
            let allowedDecimalDigits = isCoin ? 7 : 4
            if decimalPart.count > allowedDecimalDigits {
                return false
            }
        }
        
        textField.text = (rawInput)
        return false
    }


}

func formatCoinValue(_ value: Double) -> String {
   let formatter = NumberFormatter()
   formatter.locale = Locale(identifier: "en_US_POSIX")
   formatter.numberStyle = .decimal
   formatter.minimumFractionDigits = 0
   formatter.maximumFractionDigits = 16
   formatter.usesGroupingSeparator = false
   return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
}
