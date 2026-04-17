//
//  BuyCoinVC.swift
//  TapTap
//
//  Created by cqlm2 on 12/03/25.
//

import UIKit
import SafariServices

protocol BuyCoinRefreshProtocol : NSObject {
    func refreshBuyCoin(needRefresh:Bool)
}

class BuyCoinVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var coinImgVw: UIImageView!
    @IBOutlet weak var totalBalanceLbl: UILabel!
    @IBOutlet weak var coinPriceLbl: UILabel!
    @IBOutlet weak var amountTF: NoPasteTextField!
    @IBOutlet weak var coinAmountLbl: UILabel!
    @IBOutlet weak var coinNameLbl: UILabel!
    @IBOutlet weak var coinMainNameLbl: UILabel!
    @IBOutlet weak var btnBuyCoin: UIButton!
    
    var tokenBody : TokenListModel?
    var coinType : coinTypeEnum = .USDT
    var viewModel = WalletViewModel()
    var totalBalance : String?
    var walletAddress : String?
    var buyCoinRefreshDelegate: BuyCoinRefreshProtocol?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.totalBalanceLbl.text = self.totalBalance
        self.initializeCoinInfo()
        self.amountTF.delegate = self
    }

    @IBAction func btnBuyCoinAction(_ sender: UIButton) {
        let amount = amountTF.text?.replacingOccurrences(of: "$0", with: "")
        if amount?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter amount", comment: ""))
            return
        }
        
        if self.coinType == .IGSC {
            self.showAlertForIGSC()
        } else {
            self.openWebForBuyCoin()
        }
        
    }
    
    @IBAction func btnShowHideBalance(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        self.totalBalanceLbl.isHidden = sender.isSelected
    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.buyCoinRefreshDelegate?.refreshBuyCoin(needRefresh: true)
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension BuyCoinVC : UITextFieldDelegate {
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        if let text = textField.text, !text.isEmpty {
            let formattedText = formatPrice(text)
            textField.text = formattedText
            let cleanText = formattedText.replacingOccurrences(of: "$", with: "") // Remove `$` for callback
            let coins = String(format: "%.4f", calculateCoinFromPrice(amount: Double(cleanText) ?? 0))
            self.coinAmountLbl.text = coins
        } else {
            textField.text = "$" // Show only `$` when empty
        }
    }
    
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        // Prevent removing `$` completely
        if textField.text == "$" && string.isEmpty {
            return false
        }
        
        // Ensure `$` is always at the beginning
        var newText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
        
        if !newText.hasPrefix("$") {
            newText = "$" + newText
            textField.text = newText
            return false
        }
        
        // Allow only numbers and a single decimal point
        let allowedCharacters = CharacterSet(charactersIn: "0123456789.")
        let characterSet = CharacterSet(charactersIn: newText.replacingOccurrences(of: "$", with: ""))
        if !allowedCharacters.isSuperset(of: characterSet) {
            return false
        }
        
        // Ensure only two decimal places
        if let decimalIndex = newText.firstIndex(of: ".") {
            let decimalPart = newText[decimalIndex...]
            if decimalPart.count > 3 { // Includes "."
                return false
            }
        }
        
        if newText.count > 6 {
            return false
        }
        
        textField.text = newText
        
        return false
        
    }
    
    // Function to format price with two decimal places
    func formatPrice(_ text: String) -> String {
        let cleanText = text.replacingOccurrences(of: "$", with: "").trimmingCharacters(in: .whitespaces)
        if let value = Double(cleanText) {
            return "$" + String(format: "%.0f", value)
        }
        return "$"
    }
    
}

extension BuyCoinVC {
    
    private func initializeCoinInfo() {
        if let coinData = self.tokenBody {
            self.coinImgVw.image = UIImage(named: coinData.coinImg ?? "")
            self.btnBuyCoin.setTitle("Continue to transak", for: .normal)
            self.titleLbl.text = "\(NSLocalizedString("Buy", comment: "")) \(coinData.coinName ?? "")"
            self.coinMainNameLbl.text = coinData.coinName ?? ""
            self.coinPriceLbl.text = "\(coinData.coinName ?? "") . $\(coinData.currentRate ?? "0")"
            self.coinNameLbl.text = coinData.coinName ?? ""
            self.viewModel.getWalletAddress(userID: String(Store.userDetails?.id ?? 0), showLoader: true) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success(let response):
                    DispatchQueue.main.async {
                        self.walletAddress = self.coinType == .XRP ? response.xrpWallet : self.coinType == .USDT ? response.usdtWallet :  self.coinType == .BNB ? response.bnbWallet : self.coinType == .ETHEREUM ? response.ethWallet :  self.coinType == .SOLANA ? response.solWallet : response.igscoinWallet
                      
                    }
                case .failure(let error):
                    print("BuyCoinVC getWalletAddress API ERROR----", error.localizedDescription)
                }
            }
        }
    }
    
    func openWebForBuyCoin() {
        if let wallerAddress = self.walletAddress ,wallerAddress != "", let amount = self.amountTF.text?.replacingOccurrences(of: "$", with: "") {
            let cryptoCurrency = self.coinType == .XRP ? coinTypeEnum.XRP.rawValue : self.coinType == .USDT ?  coinTypeEnum.USDT.rawValue : self.coinType == .SOLANA ? coinTypeEnum.SOLANA.rawValue : self.coinType == .ETHEREUM ? coinTypeEnum.ETHEREUM.rawValue : coinTypeEnum.BNB.rawValue
            self.viewModel.buyCoin(walletAddress: wallerAddress, amount: Float(amount) ?? 0.0, cryptoCurrency: cryptoCurrency ) { [weak self] result, httpCode in
                guard let self = self else { return }
                switch result {
                case .success(let response) :
                    DispatchQueue.main.async {
                        print("buyCoin API Result----", response.checkoutURL ?? "")
                        
                        if let checkoutURL = response.checkoutURL, !checkoutURL.isEmpty {
                            self.openSafari(urlString: checkoutURL)
                        }
                        
//                        let stry = UIStoryboard(name: "Payments", bundle: nil)
//                        guard let vc = stry.instantiateViewController(withIdentifier: "PaymentWebViewVC") as? PaymentWebViewVC else { return }
//                        vc.hidesBottomBarWhenPushed = true
//                        vc.transakURL = response.checkoutURL ?? ""
//                        vc.userWalletAddress = wallerAddress
//                        vc.coinType = self.coinType
//                        self.navigationController?.pushViewController(vc, animated: true)
                        
                        
                        
                        
                    }
                case .failure(let error): print("buyCoin API error--",error)
                }
            }
        }
    }    
    
    private func showAlertForIGSC() {
        if self.coinType == .IGSC {
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "SwapAlertPopupVC") as? SwapAlertPopupVC else { return }
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overCurrentContext
            vc.callBack = { [weak self] isContinue in
                guard let self = self else { return }
                if isContinue {
                    self.openWebForBuyCoin()
                } else {
                    self.buyCoinRefreshDelegate?.refreshBuyCoin(needRefresh: true)
                    self.navigationController?.popViewController(animated: true)
                }
            }
            self.present(vc, animated: true)
        }
    }
    
    private func calculateCoinFromPrice(amount: Double) -> Double {
        guard let rate = Double(self.tokenBody?.currentRate ?? "0") else { return 0 }
        let coinVal = amount / rate
        print("calculateCoinFromPrice--",coinVal)
        return coinVal
    }
    
    private func openSafari(urlString: String) {
        guard let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) else {
            return
        }
        let vc = SFSafariViewController(url: url)
        vc.delegate = self
        vc.modalPresentationStyle = .pageSheet
        self.present(vc, animated: true)
    }
    
}

extension BuyCoinVC: SFSafariViewControllerDelegate {
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true)
    }
}
