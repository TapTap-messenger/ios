//
//  CoinPreviewVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit
import SkeletonView
import WalletCore
import MBProgressHUD
import StoreKit

class CoinPreviewVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var tblVwHeight: NSLayoutConstraint!
    @IBOutlet weak var coinVolumeLbl: UILabel!
    @IBOutlet weak var coinChangeValueLbl: UILabel!
    @IBOutlet weak var coinImgVw: UIImageView!
    @IBOutlet weak var btnSwap: UIButton!
    @IBOutlet weak var buyCoinBtn: UIButton!
    @IBOutlet weak var graphImg: UIImageView!
    
    var coinType: coinTypeEnum = .USDT
    var viewModel = WalletViewModel()
    var swapViewModel = CryptoSwapViewModel()
    var tokenBody: TokenListModel?
    var bnbHistoryBody: [BnbHistoryBody]?
    var usdtHistoryBody: [UsdtHistoryBody]?
    var xrpHistoryBody: [XrpHistoryBody]?
    var solHistoryBody: [SolHistoryBody]?
    var ethHistoryBody: [EthHistoryBody]?
    var walletAddressString: String?
    var totalBalance: String?
    var currentBNBRate: Double? = 0.0
    var currentBNBCoins: String? = "0"
    var currentBNBCoinsUSD: String? = "0"
    
    private var storefrontRetryCount = 0
    private let storefrontMaxRetries = 5
    private let storefrontRetryDelay: TimeInterval = 0.6
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.buyCoinBtn.isHidden = false
        self.btnSwap.isHidden = (self.coinType == .IGSC) ? false : (self.coinType == .BNB) ? false : true
        self.tblVw.delegate = self
        self.tblVw.dataSource = self
        self.tblVw.showAnimatedGradientSkeleton()
        self.initializeCoinInfo()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(true)
        self.tblVw.removeObserver(self, forKeyPath: "contentSize")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.tblVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if (keyPath == "contentSize") {
            if let newvalue = change?[.newKey] {
                let newsize  = newvalue as! CGSize
                self.tblVwHeight.constant = newsize.height == 0 ? 200 : newsize.height
            }
        }
    }
    
    @IBAction func btnSwapCoinAction(_ sender: UIButton) {
        showSwapCoinAlert()
        
    }
    
    
    @IBAction func btnBuyCoinAction(_ sender: UIButton) {
        
        if let coinData = self.tokenBody {
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "BuyCoinVC") as? BuyCoinVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.tokenBody = coinData
            vc.coinType = self.coinType
            vc.totalBalance = coinData.coinValueInUSD
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    @IBAction func btnSendCoinAction(_ sender: UIButton) {
        if let coinData = self.tokenBody {
            
            if (Double(coinData.coinsWalletBalance ?? "0.0") ?? 0.0) <= 0 {
                let alertMessage = NSLocalizedString("Insufficient wallet balance", comment: "")
                CommonUtilities.shared.showAlert(message: alertMessage)
                return
            }
            
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinVC") as? SendCoinVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.tokenBody = coinData
            vc.coinType = self.coinType
            vc.totalBalance = self.tokenBody?.coinValueInUSD
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnReceiveCoinAction(_ sender: UIButton) {
        if let coinData = self.tokenBody {
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "ReceiveCoinVC") as? ReceiveCoinVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.tokenBody = coinData
            vc.coinType = self.coinType
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension CoinPreviewVC : SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "CoinPreviewHistoryTVC"
    }
}

extension CoinPreviewVC : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        switch self.coinType {
        case .SOLANA : return self.solHistoryBody?.count ?? 0
        default : return 1
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch self.coinType {
            
        case .USDT:
            return self.usdtHistoryBody?.count ?? 0
        case .XRP:
            return self.xrpHistoryBody?.count ?? 0
        case .IGSC:
            return self.usdtHistoryBody?.count ?? 0
        case .BNB:
            return self.bnbHistoryBody?.count ?? 0
        case .SOLANA:
            return self.solHistoryBody?[section].transaction?.message?.instructions?.count ?? 0
        case .ETHEREUM:
            return self.ethHistoryBody?.count ?? 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "CoinPreviewHistoryTVC", for: indexPath) as? CoinPreviewHistoryTVC else {
            return UITableViewCell()
        }
        
        switch self.coinType {
        case .USDT:
            cell.setDataUSDT(dataBody: self.usdtHistoryBody?[indexPath.row], myWalletAddress: self.walletAddressString ?? "", coinType: .USDT)
        case .XRP:
            cell.setDataXRP(dataBody: self.xrpHistoryBody?[indexPath.row], myWalletAddress: self.walletAddressString ?? "", coinType: .XRP)
        case .IGSC:
            cell.setDataUSDT(dataBody: self.usdtHistoryBody?[indexPath.row], myWalletAddress: self.walletAddressString ?? "", coinType: .IGSC)
        case .BNB:
            cell.setDataBNB(dataBody: self.bnbHistoryBody?[indexPath.row], myWalletAddress: self.walletAddressString ?? "", coinType: .BNB)
        case .SOLANA:
            
            cell.setDataSOLANA(isoDate: self.solHistoryBody?[indexPath.section].blockTime ?? 0,error: self.solHistoryBody?[indexPath.section].meta?.err,solInstruction: self.solHistoryBody?[indexPath.section].transaction?.message?.instructions?[indexPath.row], myWalletAddress: self.walletAddressString ?? "", coinType: .SOLANA)
        case .ETHEREUM:
            cell.setDataEth(dataBody: self.ethHistoryBody?[indexPath.row], myWalletAddress: self.walletAddressString ?? "", coinType: .ETHEREUM)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "TransactionDetailVC") as? TransactionDetailVC else { return }
        switch self.coinType {
        case .USDT:
            vc.usdtHistoryBody = self.usdtHistoryBody?[indexPath.row]
        case .XRP:
            vc.xrpHistoryBody  = self.xrpHistoryBody?[indexPath.row]
        case .IGSC:
            vc.usdtHistoryBody = self.usdtHistoryBody?[indexPath.row]
        case .BNB:
            vc.bnbHistoryBody  = self.bnbHistoryBody?[indexPath.row]
        case .SOLANA:
            vc.solHistoryBody  = self.solHistoryBody?[indexPath.section]
            vc.solIndex        = indexPath.row
        case .ETHEREUM:
            vc.ethHistoryBody  = self.ethHistoryBody?[indexPath.row]
        }
        vc.hidesBottomBarWhenPushed = true
        vc.coinType = self.coinType
        vc.myWalletAddress = self.walletAddressString ?? ""
        vc.currentPrice = self.tokenBody?.currentRate ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}


extension CoinPreviewVC {
    
    
    fileprivate func showSwapCoinAlert() {
        if let walletAddressString = self.walletAddressString, let BNBRate = self.currentBNBRate {
            
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "MannualSwapCoinPopupVC") as? MannualSwapCoinPopupVC else { return }
            vc.swapType = self.coinType == .IGSC ? .BNBtoIGSC : .IGSCtoBNB
            vc.modalTransitionStyle = .crossDissolve
            vc.currentBNBRate =  BNBRate
            vc.coinAmount = self.currentBNBCoins ?? "0"
            vc.coinAmountInUSD = self.currentBNBCoinsUSD ?? "$0"
            vc.modalPresentationStyle = .overCurrentContext
            vc.callBack = { [weak self] amount,totpCode in
                guard let self = self else { return }
                print("Swap amount is-------",(amount))
                if self.coinType == .IGSC {
                    self.swaCoin(endPoint: .swapBnbToIgsc, walletAddressString: walletAddressString, amount: amount, totpCode: totpCode)
                    
                } else if self.coinType == .BNB {
                    self.swaCoin(endPoint: .swapIgscToBnb, walletAddressString: walletAddressString, amount: amount, totpCode: totpCode)
                }
                
            }
            self.present(vc, animated: true)
        }
    }
    
    
    
    
    
    fileprivate func swaCoin(endPoint:walletAPIEndPoint,walletAddressString:String,amount: String,totpCode: String) {
        
        do {
            let mnemonic = try loadEncryptedMnemonic()
            
            if mnemonic.isEmpty {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
                return
            }
            
            guard let wallet =  HDWallet(mnemonic: mnemonic, passphrase: "") else { return }
            
            DispatchQueue.main.async {
                MBProgressHUD.showAdded(to: self.view, animated: true)
            }
            
            swapViewModel.swapBNBIGSC(endpoint: endPoint,wallet: wallet, totpCode: totpCode, amount: (amount)) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(_) :
                DispatchQueue.main.async {
                    MBProgressHUD.hide(for: self.view, animated: true)
                    CommonUtilities.shared.showAlert(message: "Coin swapped successfully 🎉")
                    self.navigationController?.popViewController(animated: true)
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    MBProgressHUD.hide(for: self.view, animated: true)
                }
                print(error.localizedDescription)
            }
        }
            
        } catch {
            print("Failed to create web3 instance: \(error)")
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
        }
        
    }

    
    
    fileprivate func initializeCoinInfo() {
        if let coinData = self.tokenBody {
            self.coinImgVw.image = UIImage(named: coinData.coinImg ?? "")
           
            let valInUSD = (Double(coinData.coinsWalletBalance ?? "0") ?? 0) * (Double(coinData.currentRate ?? "0") ?? 0)
            
            let formatter = NumberFormatter()
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 13
            formatter.numberStyle = .decimal
            formatter.decimalSeparator = "."
            formatter.locale = Locale(identifier: "en_US_POSIX")
            
            let formattedAmount = formatter.string(from: NSNumber(value: valInUSD)) ?? "0"
            self.coinVolumeLbl.text = "$\(formattedAmount)"
            
            
            self.buyCoinBtn.setTitle("Continue to transak", for: .normal)
            self.coinChangeValueLbl.text = (coinData.change?.contains("-") == true) ? "\(coinData.change ?? "0")" : "+\(coinData.change ?? "0")"
            self.coinChangeValueLbl.textColor = (coinData.change?.contains("-") == true) ?  #colorLiteral(red: 0.9176470588, green: 0.07843137255, blue: 0.1843137255, alpha: 1) : #colorLiteral(red: 0.05490196078, green: 1, blue: 0.03529411765, alpha: 1)
            self.graphImg.image = (coinData.change?.contains("-") == true) ? UIImage(named: "lowGraph") : UIImage(named: "highGraph")
            self.getWalletAddress()
            //self.getExchangeEnabled()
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
        self.buyCoinBtn.isHidden = true
        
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
                    self.buyCoinBtn.isHidden = !enabled
                }
            case .failure(_):
                DispatchQueue.main.async {
                    self.buyCoinBtn.isHidden = true
                }
            }
        }
        
    }
    
    
    fileprivate func getWalletAddress() {//(Store.userDetails?.id ?? 0).description
        self.viewModel.getWalletAddress(userID: String(Store.userDetails?.id ?? 0)) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                
                DispatchQueue.main.async {
                    switch self.coinType {
                    case .USDT:
                        self.walletAddressString = response.usdtWallet
                    case .XRP:
                        self.walletAddressString = response.xrpWallet
                    case .IGSC:
                        self.walletAddressString = response.igscoinWallet
                    case .BNB:
                        self.walletAddressString = response.bnbWallet
                    case .SOLANA:
                        self.walletAddressString = response.solWallet
                    case .ETHEREUM:
                        self.walletAddressString = response.ethWallet
                    }
                    self.getTransactionHistoryList()
                }
            case .failure(let error):
                print("getWalletAddress API error in CoinPreview VC----",error.localizedDescription)
                DispatchQueue.main.async {
                    self.setNoData(count: 0)
                    self.tblVw.reloadData()
                    self.tblVw.hideSkeleton()
                }
            }
        }
    }
    
    fileprivate func getTransactionHistoryList() {
        self.viewModel.getTransactionHistory(coinType: self.coinType) { [weak self] result, httpCode in
            guard let self = self else { return }
            switch result {
            case .success(let response) :
                DispatchQueue.main.async {
                    switch self.coinType {
                    case .USDT:
                        self.usdtHistoryBody = response.usdtHistory
                        self.setNoData(count: response.usdtHistory?.count ?? 0)
                    case .XRP:
                        self.xrpHistoryBody = response.xrpHistory
                        self.setNoData(count: response.xrpHistory?.count ?? 0)
                    case .IGSC:
                        self.usdtHistoryBody = response.igscHistory
                        self.setNoData(count: response.igscHistory?.count ?? 0)
                    case .BNB:
                        self.setNoData(count: response.bnbHistory?.count ?? 0)
                        self.bnbHistoryBody = response.bnbHistory?.reversed()
                    case .SOLANA:
                        
                        let filteredTransactions = response.solHistory?.compactMap { transaction -> SolHistoryBody? in
                         var transaction = transaction
                                  guard let instructions = transaction.transaction?.message?.instructions else {
                                return nil
                            }
                            
                            // Filter instructions that involve your wallet
                            let relevantInstructions = instructions.filter { instruction in
                                let source = instruction.parsed?.info?.source?.lowercased() == self.walletAddressString?.lowercased()
                                let destination = instruction.parsed?.info?.destination?.lowercased() == self.walletAddressString?.lowercased()
                                return source || destination
                            }
                            
                            // Only include transactions with relevant instructions
                            guard !relevantInstructions.isEmpty else {
                                return nil
                            }
                            
                            // Create a modified transaction with only relevant instructions
                            transaction.transaction?.message?.instructions = relevantInstructions
                            return transaction
                        }
                        self.solHistoryBody = filteredTransactions
                        self.setNoData(count: self.solHistoryBody?.count ?? 0)
                           
                    case .ETHEREUM:
                        self.setNoData(count: response.ethHistory?.count ?? 0)
                        self.ethHistoryBody = response.ethHistory?.reversed()
                    }
                    
                    self.tblVw.hideSkeleton()
                    self.tblVw.reloadData()
                    
                }
                
            case .failure(let error):
                print("getTransactionHistory API error in CoinPreview VC----",error.localizedDescription)
                DispatchQueue.main.async {
                    self.setNoData(count: 0)
                    self.tblVw.hideSkeleton()
                    self.tblVw.reloadData()
                }
            }
        }
    }
    
    fileprivate func setNoData(count: Int) {
        if count == 0 {
            self.tblVw.setNoDataMessage(NSLocalizedString("No record found", comment: ""), txtColor: .white)
        } else {
            self.tblVw.backgroundView = nil
        }
    }
    
}
