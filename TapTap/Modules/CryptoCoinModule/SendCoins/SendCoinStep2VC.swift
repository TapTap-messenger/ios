//
//  SendCoinStep2VC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit

class SendCoinStep2VC: UIViewController {
    
    @IBOutlet weak var amountTF: NoPasteTextField!
    @IBOutlet weak var coinImgVw: UIImageView!
    @IBOutlet weak var coinNameLbl: UILabel!
    @IBOutlet weak var sendableCoinAmountLbl: UILabel!
    @IBOutlet weak var coinTotalBalanceLbl: UILabel!
    @IBOutlet weak var btnPreview: UIButton!
    @IBOutlet weak var sgmntCntrl: UISegmentedControl!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var totalAmountLbl: UILabel!
    
    var tokenBody : TokenListModel?
    var coinType : coinTypeEnum = .USDT
    var walletAddress: String?
    var totalBalance : String?
    var destTag : String?
    var sendinUSD = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupSegment()
        amountTF.delegate = self
        initializeCoinInfo()
    }
    
    @IBAction func btnBack(_ sender : UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func segementAction(_ sender: UISegmentedControl) {
        print(sender.selectedSegmentIndex)
        self.view.endEditing(true)
        self.btnPreview.isHidden = true
        switch sender.selectedSegmentIndex {
        case 0 :
            self.sendinUSD = true
            self.amountTF.text = "$0"
            self.amountTF.placeholder = nil
            self.sendableCoinAmountLbl.text = "\("0") \(self.coinType.rawValue)"
            self.totalAmountLbl.text = "$0"
        case 1 :
            sendinUSD = false
            self.amountTF.text = ""
            self.amountTF.placeholder = "Enter \(self.coinType.rawValue)"
            self.sendableCoinAmountLbl.text = "$0"
            self.totalAmountLbl.text = "$0"
        default:
            break
        }
    }
    
    @IBAction func btnAll(_ sender : UIButton){
        self.sendinUSD = true
        self.amountTF.resignFirstResponder()
        self.view.endEditing(true)
        self.sgmntCntrl.selectedSegmentIndex = 0
        guard let coinValueInUSD = Double(self.tokenBody?.coinValueInUSD?.replacingOccurrences(of: "$", with: "") ?? "0") else {
            self.totalAmountLbl.text = "$0"
            return
        }
        let value = abs(Double(coinValueInUSD))
        let formattedText = formatPrice(value.description)
        amountTF.text = formattedText
        let cleanText = formattedText.replacingOccurrences(of: "$", with: "") // Remove `$` for callback
        self.btnPreview.isHidden = false
        let coins = calculateCoinFromPrice(amount: Double(cleanText) ?? 0)
        let format = formatCoinValue(coins)
        self.sendableCoinAmountLbl.text = "\(format) \(self.tokenBody?.coinName ?? "")"
        self.setTotalAmount()
    }
    
    @IBAction func btnPreview(_ sender : UIButton) {
        
        if let coinData = self.tokenBody, let walletAddress = self.walletAddress, let _ = (self.sendinUSD == true) ? (self.amountTF.text) : (self.sendableCoinAmountLbl.text) {
            
            let coinsWalletBalance = Double(coinData.coinValueInUSD?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0.0
            let sendableCoinInUSD = (self.sendinUSD == true) ? Double(self.amountTF.text?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0.0 : Double(self.sendableCoinAmountLbl.text?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0.0
            
            
            if sendableCoinInUSD >= coinsWalletBalance {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Insufficient wallet balance", comment: ""))
                return
            }
            
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinStep3VC") as? SendCoinStep3VC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.walletAddress = walletAddress
            vc.destinationTag = destTag
            vc.tokenBody = self.tokenBody
            vc.totalBalance = self.totalBalance
            
            if self.sendinUSD == true {
                let coin = calculateCoinFromPrice(amount: Double(self.amountTF.text?.replacingOccurrences(of: "$", with: "") ?? "") ?? 0)
                let formatted = formatCoinValue(coin)
                vc.coinAmount = formatted
            } else {
                 let coin = Double(self.amountTF.text?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0
                let formatted = formatCoinValue(coin)
                vc.coinAmount = formatted
            }
            vc.coinType = self.coinType
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
}

extension SendCoinStep2VC {
    
    private func setupSegment() {
        sgmntCntrl.setTitle(self.coinType.rawValue, forSegmentAt: 1)
        let font = UIFont(name: "SpaceGrotesk-Medium", size: 12) ?? UIFont.systemFont(ofSize: CGFloat(12),weight: .medium)
        let normalAttribute: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: AppColors.textColor.value]
        let selectedAttribute: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black]
        self.sgmntCntrl.setTitleTextAttributes(normalAttribute, for: .normal)
        self.sgmntCntrl.setTitleTextAttributes(selectedAttribute, for: .selected)
    }
    
    private func initializeCoinInfo() {
        if let coinData = self.tokenBody {
            coinImgVw.image = UIImage(named: coinData.coinImg ?? "")
            coinNameLbl.text = coinData.coinName ?? ""
            titleLbl.text = "\(NSLocalizedString("Send", comment: "")) \(coinData.coinName ?? "")"
            sendableCoinAmountLbl.text = "\("0") \(coinData.coinName ?? "")"
            coinTotalBalanceLbl.text = "\(coinData.coinsWalletBalance ?? "0") \(NSLocalizedString("available", comment: ""))"
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func calculateCoinFromPrice(amount: Double) -> Double {
        guard let rate = Double(self.tokenBody?.currentRate ?? "0") else { return 0 }
        let coinVal = amount / rate
        return coinVal
    }
     
    private func calculateCoinPriceFromQuantity(quantity: Double) -> Double {
        guard let coinPrice = Double(self.tokenBody?.currentRate ?? "0") else { return 0 }
        let totalValue = coinPrice * quantity
        return totalValue
    }
    
    private func setTotalAmount() {
        let usdAmount = (self.sendinUSD == true) ? (self.amountTF.text) : (self.sendableCoinAmountLbl.text)
        guard let formatedAmount = usdAmount?.replacingOccurrences(of: "$", with: ""), let doubleAmount = Double(formatedAmount) else { return }
         let finalAmount = doubleAmount + 0.06
        let formatCoinValue = formatCoinValue(finalAmount)
        self.totalAmountLbl.text = "$\(formatCoinValue)"
    }
    
}

extension SendCoinStep2VC: UITextFieldDelegate {
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if self.sendinUSD {
            if let text = textField.text, !text.isEmpty, text != "$0" ,text != "$" {
                let formattedText = formatPrice(text)
                textField.text = formattedText
                let cleanText = formattedText.replacingOccurrences(of: "$", with: "") // Remove `$` for callback
                self.btnPreview.isHidden = false
                let coins = calculateCoinFromPrice(amount: Double(cleanText) ?? 0)
                let formatted = formatCoinValue(coins)
                //String(format: "%.4f", calculateCoinFromPrice(amount: Double(cleanText) ?? 0))
                self.sendableCoinAmountLbl.text = "\(formatted) \(self.tokenBody?.coinName ?? "")"
                self.setTotalAmount()
            } else {
                textField.text = "$0" // Show only `$` when empty
                self.btnPreview.isHidden = true
                self.totalAmountLbl.text = "$0"
            }
        } else {
            if let text = textField.text, !text.isEmpty ,text != "0" {
                self.btnPreview.isHidden = false
                let formattedText = formatPrice(text)
                textField.text = formattedText
                let cleanText = formattedText.replacingOccurrences(of: "$", with: "")
                let usdVal = calculateCoinPriceFromQuantity(quantity: Double(cleanText) ?? 0)
                let formatted = formatCoinValue(usdVal)
                //String(format: "%.3f", calculateCoinPriceFromQuantity(quantity: Double(cleanText) ?? 0))
                self.sendableCoinAmountLbl.text = "$\(formatted)"
                self.setTotalAmount()
            } else {
                textField.text = "" // Show empty
                self.btnPreview.isHidden = true
                self.totalAmountLbl.text = "$0"
            }
        }
        
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let normalizedString = string.replacingOccurrences(of: ",", with: ".")
        var currentText = textField.text ?? ""
        
        if let textRange = Range(range, in: currentText) {
            currentText = currentText.replacingCharacters(in: textRange, with: normalizedString)
        }
        
        let rawInput = currentText.replacingOccurrences(of: "$", with: "")
        
        // Prevent deleting the "$" if only "$" is left
        if sendinUSD, textField.text == "$", string.isEmpty {
            return false
        }
        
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
            let allowedDecimalDigits = sendinUSD ? 2 : 6
            if decimalPart.count > allowedDecimalDigits {
                return false
            }
        }
        
        
        textField.text = sendinUSD ? ("$" + rawInput) : (rawInput)
        return false
    }


    
    // Function to format price with two decimal places
    func formatPrice(_ text: String) -> String {
        let cleanText = text
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        
        if let value = Double(cleanText) {
           
                let formated = formatCoinValue(value)
            
            return (self.sendinUSD == true) ? ("$" + formated) : (formated)
        }
        return (self.sendinUSD == true) ? "$0.00" : "0.0"
    }
    
}
