//
//  SendCoinToPostVC.swift
//  TapTap
//
//  Created by cqlm2 on 20/03/25.
//

import UIKit
import SkeletonView
import StoreKit

class SendCoinToPostVC: UIViewController, BuyCoinRefreshProtocol {
    
    func refreshBuyCoin(needRefresh: Bool) {
        if needRefresh {
            self.showSkelton()
            self.setUserDetails()
        }
    }
    
    
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var amountTF: NoPasteTextField!
    @IBOutlet weak var remainingInUSDLbl: UILabel!
    @IBOutlet weak var remainingInIGSCLbl: UILabel!
    @IBOutlet weak var btnPreview: UIButton!
    @IBOutlet weak var btnBuyCoin: UIButton!
    @IBOutlet weak var logoNameVw: UIView!
    @IBOutlet weak var addAmountVw: UIView!
    @IBOutlet weak var btnSendAll: UIButton!
    @IBOutlet weak var btnSwitch: UIButton!
    @IBOutlet weak var enterAmountLbl: UILabel!
    @IBOutlet weak var amountTypeImg: UIImageView!
    @IBOutlet weak var valueTypeImg: UIImageView!
    @IBOutlet weak var sendableCoinAmountLbl: UILabel!
    
    var userDataObj : HomeListModelBody?
    var viewModel   = WalletViewModel()
    var currentRate : Double?
    var igscBalance : Double?
    var tokenBody   : TokenListModel?
    var otherUserWalletAddress: String?
    var totalBalance: String?
    var storyId: Int?
    var isUSD = false
    private var storefrontRetryCount = 0
    private let storefrontMaxRetries = 5
    private let storefrontRetryDelay: TimeInterval = 0.6
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.btnBuyCoin.isHidden = true
        self.amountTF.delegate = self
        self.showSkelton()
        self.setUserDetails()
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

    
    @IBAction func btnAllAction(_ sender: UIButton) {
        self.amountTF.resignFirstResponder()
        self.view.endEditing(true)
        isUSD = false
        self.amountTypeImg.image =  UIImage(named: "sendCoinIcon")
        self.valueTypeImg.image = UIImage(named: "iconDoller")
        self.btnPreview.isHidden = false
        let formattedText = formatPrice(self.remainingInIGSCLbl.text ?? "")
        self.amountTF.text = formattedText
        let cleanText = formattedText.replacingOccurrences(of: "$", with: "")
        let usdVal = calculateCoinPriceFromQuantity(quantity: Double(cleanText) ?? 0)
        let formatted = formatCoinValue(usdVal)
        self.sendableCoinAmountLbl.text = "$\(formatted)"

    }
    
    @IBAction func btnBuyIGSCAction(_ sender: UIButton) {
        if let coinData = self.tokenBody {
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "BuyCoinVC") as? BuyCoinVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.tokenBody = coinData
            vc.coinType = .IGSC
            vc.buyCoinRefreshDelegate = self
            vc.totalBalance = coinData.coinValueInUSD ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnSwitchAction(_ sender: UIButton) {
        self.isUSD.toggle()
        self.amountTF.text = (isUSD == true) ? "$0" : ""
        self.amountTF.resignFirstResponder()
        self.sendableCoinAmountLbl.text = (isUSD == true) ? "0" : "$0"
        self.amountTypeImg.image = (isUSD == true) ? UIImage(named: "iconDoller") : UIImage(named: "sendCoinIcon")
        self.valueTypeImg.image = (isUSD == true) ? UIImage(named: "sendCoinIcon") : UIImage(named: "iconDoller")
        print("amount is in IGSC", isUSD)
    }
    
    @IBAction func btnPreviewAction(_ sender: UIButton) {
        self.view.endEditing(true)
    
        if let tokenBody = self.tokenBody, let userData = self.userDataObj, let otherUserWalletAddress = self.otherUserWalletAddress {
            
            let coinsWalletBalance = Double(tokenBody.coinValueInUSD?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0.0
            let sendableCoinInUSD = (self.isUSD == true) ? (Double(self.amountTF.text?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0.0) : (Double(self.sendableCoinAmountLbl.text?.replacingOccurrences(of: "$", with: "") ?? "0.0") ?? 0.0)
            
            if sendableCoinInUSD >= coinsWalletBalance {
                let alertMessage = NSLocalizedString("Insufficient wallet balance", comment: "")
                CommonUtilities.shared.showAlert(message: alertMessage)
                return
            }
            
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "PreviewSendCoinToPostVC") as? PreviewSendCoinToPostVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.userDataObj = userData
            vc.tokenBody = tokenBody
            vc.otherUserWalletAddress = otherUserWalletAddress
            vc.sendAmountInUSD = (self.isUSD == true) ? self.amountTF.text : self.sendableCoinAmountLbl.text
            vc.sendAmountInCoin = (self.isUSD == true) ? self.sendableCoinAmountLbl.text : self.amountTF.text
            vc.storyId = self.storyId
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}


extension SendCoinToPostVC {

    private func setUserDetails() {
        if let userInfo = self.userDataObj {
            userNameLbl.text = "To \(userInfo.username ?? "")"
            userImgVw.imageLoad2(imageUrl: userInfo.userImage ?? "")
            amountTF.text = ""
            isUSD = false
            sendableCoinAmountLbl.text = "$0"
            btnPreview.isHidden = true
           // self.getExchangeEnabled()
            viewModel.getCoinBalance(coinType: .IGSC) { [weak self] result, httpCode in
                guard let self = self else { return }
                switch result {
                case .success(let response):
                    DispatchQueue.main.async {
                        self.igscBalance = response.igscoinBalance ?? 0.0
                        self.remainingInIGSCLbl.text = response.igscoinBalance?.description ?? "0"
                        self.setCoinDetails()
                    }
                case .failure(let error):
                    DispatchQueue.main.async {
                        self.navigationController?.popViewController(animated: true)
                        print("Error in getCoinBalance API in SendCoinToPostVC", error.localizedDescription)
                    }
                }
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    
    fileprivate func getCurrentStorefront() -> SKStorefront? {
        if let storefront = SKPaymentQueue.default().storefront {
            return storefront
        }
        return nil
    }
    
    fileprivate func getExchangeEnabled() {
        self.btnBuyCoin.isHidden = true
        
        // Try to get storefront; if nil/empty, retry a few times before giving up
        guard let storeFront = self.getCurrentStorefront(),
              !storeFront.countryCode.isEmpty else {
            if storefrontRetryCount < storefrontMaxRetries {
                storefrontRetryCount += 1
                DispatchQueue.main.asyncAfter(deadline: .now() + storefrontRetryDelay) { [weak self] in
                    self?.getExchangeEnabled()
                }
            } else {
                print("can not get storeFront")
            }
            return
        }
        
        let code = storeFront.countryCode
        viewModel.exchangeEnableAPI(storefront: code) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let model):
                DispatchQueue.main.async {
                    let enabled = model.exchangeEnabled ?? false
                    self.btnBuyCoin.isHidden = !enabled
                }
            case .failure(_):
                DispatchQueue.main.async {
                    self.btnBuyCoin.isHidden = true
                }
            }
        }
        
    }
    
    private func setCoinDetails() {
        
        viewModel.getCoinLivePrice(url: LivePricesURL.IGSC.rawValue) { [weak self] result, httpCode in
            guard let self = self else { return }
            defer { self.hideSkelton() }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    if let value = response.data,value.count > 0 {
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let valInUSD = (self.igscBalance ?? 0.0) * (response.data?.first?.ticker?.latest ?? 0.0)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        let obj = TokenListModel(coinImg: "IGSCicon", coinName: "IGSC",change: change,coinsWalletBalance: self.igscBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: response.data?.first?.ticker?.latest?.description ?? "$0", coinType: .IGSC)
                        self.tokenBody = obj
                        self.currentRate = response.data?.first?.ticker?.latest ?? 0.0
                        self.remainingInUSDLbl.text = "$\(roundedvalInUSD.description)"
                    }
                    
                }
                
            case .failure(let error):
                print("Error in getCoinLivePrice of igsc_usdt API in SendCoinToPostVC", error.localizedDescription)
            }
        }
       
    }
    
    private func showSkelton() {
        DispatchQueue.main.async {
            
            self.enterAmountLbl.showAnimatedGradientSkeleton()
            self.btnSwitch.showAnimatedGradientSkeleton()
            self.btnSendAll.showAnimatedGradientSkeleton()
            self.addAmountVw.showAnimatedGradientSkeleton()
            self.userImgVw.showAnimatedGradientSkeleton()
            self.userNameLbl.showAnimatedGradientSkeleton()
            self.amountTF.showAnimatedGradientSkeleton()
            self.logoNameVw.showAnimatedGradientSkeleton()
            self.view.layoutIfNeeded()
        }
        
    }
    
    private func hideSkelton() {
        DispatchQueue.main.async {
            self.enterAmountLbl.hideSkeleton()
            self.userImgVw.hideSkeleton()
            self.userNameLbl.hideSkeleton()
            self.amountTF.hideSkeleton()
            self.logoNameVw.hideSkeleton()
            self.addAmountVw.hideSkeleton()
            self.btnSwitch.hideSkeleton()
            self.btnSendAll.hideSkeleton()
        }
       
    }
    
    private func calculateCoinFromPrice(amount: Double) -> Double {
        guard let rate = (self.currentRate) else { return 0 }
        let coinVal = amount / rate
        print("calculateCoinFromPrice--",coinVal)
        return coinVal
    }
     
    private func calculateCoinPriceFromQuantity(quantity: Double) -> Double {
        guard let coinPrice = (self.currentRate) else { return 0 }
        let totalValue = coinPrice * quantity
        return totalValue
    }
    
    
}


extension SendCoinToPostVC : UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        if isUSD {
            if let text = textField.text, !text.isEmpty, text != "$0" ,text != "$" {
                let formattedText = formatPrice(text)
                textField.text = formattedText
                let cleanText = formattedText.replacingOccurrences(of: "$", with: "") // Remove `$` for callback
                self.btnPreview.isHidden = false
                let coins = calculateCoinFromPrice(amount: Double(cleanText) ?? 0)
                let format = formatCoinValue(coins)
                self.sendableCoinAmountLbl.text = "\(format)"
            } else {
                textField.text = "$0" // Show only `$` when empty
                self.btnPreview.isHidden = true
            }
        } else {
            if let text = textField.text, !text.isEmpty ,text != "0" {
                self.btnPreview.isHidden = false
                let formattedText = formatPrice(text)
                textField.text = formattedText
                let cleanText = formattedText.replacingOccurrences(of: "$", with: "")
                let usdVal = calculateCoinPriceFromQuantity(quantity: Double(cleanText) ?? 0)
                let formatted = formatCoinValue(usdVal)
                self.sendableCoinAmountLbl.text = "$\(formatted)"
            } else {
                textField.text = "" // Show empty
                self.btnPreview.isHidden = true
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
        if isUSD, textField.text == "$", string.isEmpty {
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
            let allowedDecimalDigits = isUSD ? 2 : 6
            if decimalPart.count > allowedDecimalDigits {
                return false
            }
        }
        
        
        textField.text = isUSD ? ("$" + rawInput) : (rawInput)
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
            
            return (self.isUSD == true) ? ("$" + formated) : (formated)
        }
        return (self.isUSD == true) ? "$0.00" : "0.0"
    }

}

