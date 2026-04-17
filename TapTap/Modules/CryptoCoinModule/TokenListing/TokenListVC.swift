//
//  TokenListVC.swift
//  TapTap
//
//  Created by cqlm2 on 15/01/25.


import UIKit
import SkeletonView
import WalletCore

var shouldShowSwapAlert = true

class TokenListVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var balanceLbl: UILabel!
    @IBOutlet weak var balanceView: UIView!
    @IBOutlet weak var btnMore: UIButton!
    
    var isFromPush = false
    var pushMsg: String? = ""
    let refreshControl = UIRefreshControl()
    private var viewModel = WalletViewModel()
    private var swapViewModel = CryptoSwapViewModel()
    var coinType: coinTypeEnum = .USDT
    var tokenBody: [TokenListModel] = []
    
    var xrpBalance: Double? = 0.0
    var bnbBalance: Double? = 0.0
    var bnbCoinBalance: Double? = 0.0
    var usdtBalance: Double? = 0.0
    var igscBalance: Double? = 0.0
    var solanaBalance: Double? = 0.0
    var ethereumBalance: Double? = 0.0
    
    var xrpBalanceUSD: Double = 0.0
    var bnbBalanceUSD: Double = 0.0
    var usdtBalanceUSD: Double = 0.0
    var igscBalanceUSD: Double = 0.0
    var solanaBalanceUSD: Double = 0.0
    var ethereumBalanceUSD: Double = 0.0
    
    override func viewDidLoad() {
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        self.tblVw.tableFooterView = UIView()
        self.balanceView.showAnimatedGradientSkeleton()
        self.tblVw.showAnimatedGradientSkeleton()
        self.setUIMenu()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.checkRegisterUserWallet()
    }
    
    @objc func refreshListing() {
        self.refreshControl.beginRefreshing()
        self.getAllCoinBalance()
    }

    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnShowHide(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        self.balanceLbl.isHidden = sender.isSelected
    }
    
}

extension TokenListVC: SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "TokenListTVC"
    }
    
}

extension TokenListVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tokenBody.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "TokenListTVC", for: indexPath) as? TokenListTVC else { return UITableViewCell() }
        cell.listing = self.tokenBody[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "CoinPreviewVC") as? CoinPreviewVC else { return }
        let currentBNBObj = self.tokenBody[indexPath.row].coinType == .IGSC ? self.tokenBody.first(where: {$0.coinType == .BNB}) : self.tokenBody.first(where: {$0.coinType == .IGSC})
        vc.hidesBottomBarWhenPushed = true
        vc.tokenBody = self.tokenBody[indexPath.row]
        vc.coinType = self.tokenBody[indexPath.row].coinType
        vc.totalBalance = self.balanceLbl.text ?? ""
        vc.currentBNBRate = Double(currentBNBObj?.currentRate ?? "0") ?? 0.0
        vc.currentBNBCoins = currentBNBObj?.coinsWalletBalance ?? "0"
        vc.currentBNBCoinsUSD = currentBNBObj?.coinValueInUSD ?? "$0"
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}

extension TokenListVC {
    
    fileprivate func checkTotalBalanceChange() {
        let currentWalletBalance = getTotalCoinBalance()
        let lastWalletBalance = UserDefaults.standard.double(forKey: DefaultKeys.lastWalletBalance.rawValue)
        
        if lastWalletBalance == 0.0 && UserDefaults.standard.object(forKey: DefaultKeys.lastWalletBalance.rawValue) == nil {
            UserDefaults.standard.set(currentWalletBalance, forKey: DefaultKeys.lastWalletBalance.rawValue)
        } else if currentWalletBalance > lastWalletBalance {
            self.viewModel.sendPushToReceiver(userId: String(Store.userDetails?.id ?? 0), message: "You just received coins!", showLoader: false)
            UserDefaults.standard.set(currentWalletBalance, forKey: DefaultKeys.lastWalletBalance.rawValue)
        } else {
            UserDefaults.standard.set(currentWalletBalance, forKey: DefaultKeys.lastWalletBalance.rawValue)
        }
        
    }
    
    //MARK: Get total balance from all coins
    fileprivate func getTotalCoinBalance() -> Double {
        var total = 0.0
        for i in 0..<(self.tokenBody.count) {
            total = total + (Double(self.tokenBody[i].coinsWalletBalance ?? "0") ?? 0)
        }
        return total
    }
    
    fileprivate func getTotalBalanceInUSD() -> String {
        let balance = (self.xrpBalanceUSD) + (self.usdtBalanceUSD)
        let balance2 =  (self.bnbBalanceUSD) + (self.igscBalanceUSD)
        let balance3 = (self.solanaBalanceUSD) + (self.ethereumBalanceUSD)
        let finalBalance = balance + balance2 + balance3
        return roundToMax2Decimals(finalBalance).description
    }
    
    
    //MARK: Get Balance of all coins
    fileprivate func getAllCoinBalance() {
        
        self.refreshControl.attributedTitle = NSAttributedString(string: "Refreshing....")
        self.refreshControl.addTarget(self, action: #selector(self.refreshListing), for: .valueChanged)
        self.refreshControl.tintColor = AppColors.yellowNew.value
        self.tblVw.refreshControl = refreshControl
        self.tokenBody.removeAll()
        self.refreshControl.endRefreshing()
        
        if let cryptoData = Store.cryptoData, !cryptoData.isEmpty {
            self.tokenBody = cryptoData.sorted(by: {$0.coinName ?? "" > $1.coinName ?? ""}).unique(map: {$0.coinName})
            self.balanceView.hideSkeleton(transition: .crossDissolve(0.25))
            self.balanceLbl.text = Store.cryptoInUSD ?? "$0.0"
            self.tblVw.hideSkeleton(transition: .crossDissolve(0.25))
            self.tblVw.reloadData()
        } else {
            self.balanceView.showAnimatedGradientSkeleton(transition: .crossDissolve(0.25))
            self.tblVw.showAnimatedGradientSkeleton(transition: .crossDissolve(0.25))
        }
        
        
        let group = DispatchGroup()
        
        group.enter()
        self.viewModel.getCoinBalance(coinType: .USDT) { [weak self] result, httpCode in
            defer { group.leave() }
            switch result {
            case .success(let coinBalance): self?.usdtBalance = coinBalance.usdtBalance ?? 0.0
            case .failure(let error): print("USDT balance error-",error.localizedDescription)
            }
        }
        
        group.enter()
        self.viewModel.getCoinBalance(coinType: .BNB) { [weak self] result, httpCode in
            defer { print("getCoinBalance BNB done")
                group.leave() }
            switch result {
            case .success(let coinBalance):
                self?.bnbBalance = coinBalance.bnbBalance ?? 0.0
                self?.bnbCoinBalance = coinBalance.bnbBalance ?? 0.0
            case .failure(let error): print("BNB balance error-",error.localizedDescription)
            }
        }
        
        group.enter()
        self.viewModel.getCoinBalance(coinType: .IGSC) { [weak self] result, httpCode in
            defer { print("getCoinBalance IGSC done")
                group.leave() }
            switch result {
            case .success(let coinBalance): self?.igscBalance = coinBalance.igscoinBalance ?? 0.0
            case .failure(let error): print("IGSC balance error-",error.localizedDescription)
            }
        }
        
        group.enter()
        self.viewModel.getCoinBalance(coinType: .XRP) { [weak self] result, httpCode in
            defer { print("getCoinBalance XRP done")
                group.leave() }
            switch result {
            case .success(let coinBalance): self?.xrpBalance = coinBalance.xrpBalance ?? 0.0
            case .failure(let error): print("XRP balance error-",error.localizedDescription)
            }
        }
        
        
        group.enter()
        self.viewModel.getCoinBalance(coinType: .SOLANA) { [weak self] result, httpCode in
            defer { print("getCoinBalance XRP done")
                group.leave() }
            switch result {
            case .success(let coinBalance): self?.solanaBalance = coinBalance.solanabalance ?? 0.0
            case .failure(let error): print("XRP balance error-",error.localizedDescription)
            }
        }
        
        group.enter()
        self.viewModel.getCoinBalance(coinType: .ETHEREUM) { [weak self] result, httpCode in
            defer { print("getCoinBalance ETHEREUM done")
                group.leave() }
            switch result {
            case .success(let coinBalance): self?.ethereumBalance = coinBalance.ethBalance ?? 0.0
            case .failure(let error): print("ETHEREUM balance error-",error.localizedDescription)
            }
        }
        
        group.notify(queue: .main) { [weak self] in
            self?.getAllLivePrice()
        }
        
    }
    
    //MARK: Get live price of all coins
    fileprivate func getAllLivePrice() {
        
        let group = DispatchGroup()
        
        group.enter()
        self.viewModel.getCoinLivePrice(url: LivePricesURL.XRP.rawValue) { [weak self] response, httpCode in
            defer { group.leave() }
            switch response {
            case .success(let response) :
                DispatchQueue.main.async {
                    if let value = response.data,value.count > 0 {
                        let valInUSD = (self?.xrpBalance ?? 0.0) * (response.data?.first?.ticker?.latest ?? 0.0)
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        self?.xrpBalanceUSD = valInUSD
                        let obj = TokenListModel(coinImg: "XRPIcon", coinName: "XRP",change: change,coinsWalletBalance: self?.xrpBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: response.data?.first?.ticker?.latest?.description ?? "$0", coinType: .XRP)
                        self?.upsertToken(obj)
                        
                    }
                }
            case .failure(let error):
                self?.xrpBalanceUSD = 0
                print("xrp_usdt live error---",error.localizedDescription)
            }
        }
        
        
        group.enter()
        self.viewModel.getCoinLivePrice(url: LivePricesURL.IGSC.rawValue) { [weak self] response, httpCode in
            defer { group.leave() }
            switch response {
            case .success(let response) :
                DispatchQueue.main.async {
                    if let value = response.data,value.count > 0 {
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let valInUSD = (self?.igscBalance ?? 0.0) * (response.data?.first?.ticker?.latest ?? 0.0)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        self?.igscBalanceUSD = valInUSD
                        let obj = TokenListModel(coinImg: "IGSCicon", coinName: "IGSC",change: change,coinsWalletBalance: self?.igscBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: response.data?.first?.ticker?.latest?.description ?? "$0", coinType: .IGSC)
                        self?.upsertToken(obj)
                        
                    }
                    
                }
            case .failure(let error):
                self?.igscBalanceUSD = 0
                print("igsc_usdt live error---",error.localizedDescription)
            }
            
        }
        
        
        group.enter()
        self.viewModel.getCoinLivePrice(url: LivePricesURL.BNB.rawValue) { [weak self] response, httpCode in
            defer { group.leave() }
            switch response {
            case .success(let response) :
                DispatchQueue.main.async {
                    if let value = response.data,value.count > 0 {
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let valInUSD = (self?.bnbBalance ?? 0.0) * (response.data?.first?.ticker?.latest ?? 0.0)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        self?.bnbBalanceUSD = valInUSD
                        let obj = TokenListModel(coinImg: "BNBicon", coinName: "BNB",change: change,coinsWalletBalance: self?.bnbBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: response.data?.first?.ticker?.latest?.description ?? "$0", coinType: .BNB)
                        self?.upsertToken(obj)
                        
                    }
                }
            case .failure(let error):
                self?.bnbBalanceUSD = 0
                print("bnb_usdt live error---",error.localizedDescription)
            }
        }
        
        group.enter()
        self.viewModel.getCoinLivePrice(url: LivePricesURL.USDT.rawValue) { [weak self] response, httpCode in
            defer { group.leave() }
            switch response {
            case .success(let response) :
                DispatchQueue.main.async {
                    if let value = response.data,value.count > 0 {
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let valInUSD = (self?.usdtBalance ?? 0.0) * (1)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        self?.usdtBalanceUSD = valInUSD
                        let obj = TokenListModel(coinImg: "USDTicon", coinName: "USDT",change: change,coinsWalletBalance: self?.usdtBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: response.data?.first?.ticker?.latest?.description ?? "$0", coinType: .USDT)
                        self?.upsertToken(obj)
                        
                    }
                }
            case .failure(let error):
                self?.usdtBalanceUSD = 0
                print("tether live error---",error.localizedDescription)
            }
            
        }
       
     
        group.enter()
        self.viewModel.getCoinLivePrice(url: LivePricesURL.SOLANA.rawValue) { [weak self] response, httpCode in
            defer { group.leave() }
            switch response {
            case .success(let response) :
                DispatchQueue.main.async {
                    if let value = response.data, value.count > 0 {
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let valInUSD = (self?.solanaBalance ?? 0.0) * (value.first?.ticker?.latest ?? 0.0)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        self?.solanaBalanceUSD = valInUSD
                        let obj = TokenListModel(coinImg: "solana", coinName: "SOLANA",change: change,coinsWalletBalance: self?.solanaBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: value.first?.ticker?.latest?.description ?? "$0", coinType: .SOLANA)
                        self?.upsertToken(obj)
                        
                    }
                }
            case .failure(let error):
                self?.solanaBalanceUSD = 0
                print("solana live error---",error.localizedDescription)
            }
        }
        
        
        group.enter()
        self.viewModel.getCoinLivePrice(url: LivePricesURL.ETHEREUM.rawValue) { [weak self] response, httpCode in
            defer { group.leave() }
            switch response {
            case .success(let response) :
                DispatchQueue.main.async {
                    if let value = response.data,value.count > 0 {
                        let change = String(format: "%.2f", value.first?.ticker?.change ?? 0)
                        let valInUSD = (self?.ethereumBalance ?? 0.0) * (value.first?.ticker?.latest ?? 0.0)
                        let roundedvalInUSD = roundToMax2Decimals(valInUSD)
                        self?.ethereumBalanceUSD = valInUSD
                        let obj = TokenListModel(coinImg: "ethereum", coinName: "ETHEREUM",change: change,coinsWalletBalance: self?.ethereumBalance?.description,coinValueInUSD: "$\(roundedvalInUSD)",currentRate: value.first?.ticker?.latest?.description ?? "$0", coinType: .ETHEREUM)
                        self?.upsertToken(obj)
                        
                    }
                }
            case .failure(let error):
                self?.ethereumBalanceUSD = 0
                print("ethereum live error---",error.localizedDescription)
            }
        }
        
        
        
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.refreshControl.endRefreshing()
                self.tokenBody = self.tokenBody.sorted(by: {$0.coinName ?? "" > $1.coinName ?? ""}).unique(map: {$0.coinName})
                Store.cryptoData = self.tokenBody
                self.balanceView.hideSkeleton(transition: .crossDissolve(0.25))
                self.balanceLbl.text = "$\(self.getTotalBalanceInUSD())"
                Store.cryptoInUSD = "$\(self.getTotalBalanceInUSD())"
                self.tblVw.hideSkeleton(transition: .crossDissolve(0.25))
                self.tblVw.reloadData()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    let currentBalance = Double(self.bnbCoinBalance ?? 0.0)
                    let lastBalance = UserDefaults.standard.double(forKey: DefaultKeys.lastBNBBalance.rawValue)

                    if lastBalance == 0.0 && UserDefaults.standard.object(forKey: DefaultKeys.lastBNBBalance.rawValue) == nil {
                        UserDefaults.standard.set(currentBalance, forKey: DefaultKeys.lastBNBBalance.rawValue)
                    } else if currentBalance > lastBalance {
                        
                        if shouldShowSwapAlert {
                            self.showSwapAlert()
                        }
                    } else {
                        UserDefaults.standard.set(currentBalance, forKey: DefaultKeys.lastBNBBalance.rawValue)
                    }

                }
            }
        }
    }
    
    private func upsertToken(_ token: TokenListModel) {
        if let index = self.tokenBody.firstIndex(where: { $0.coinType == token.coinType }) {
            self.tokenBody[index] = token   // replace
        } else {
            self.tokenBody.append(token)    // append
        }
    }

    
    
    //MARK: Show Swap Alert
    fileprivate func showSwapAlert(){
        shouldShowSwapAlert = false
        guard let currentBNBObj = self.tokenBody.first(where: {$0.coinType == .BNB}) else {
            return
        }
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "MannualSwapCoinPopupVC") as? MannualSwapCoinPopupVC else { return }
        vc.currentBNBRate = Double(currentBNBObj.currentRate ?? "0") ?? 0.0
        vc.coinAmount = currentBNBObj.coinsWalletBalance ?? "0"
        vc.coinAmountInUSD = currentBNBObj.coinValueInUSD ?? "$0"
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] amount,totpCode in
            guard let self = self else { return }
            self.viewModel.getWalletAddress(userID: String(Store.userDetails?.id ?? 0),showLoader: true) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success(_):
                    DispatchQueue.main.async {
                        do {
                            let mnemonic = try loadEncryptedMnemonic()
                            if mnemonic.isEmpty {
                                CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
                                return
                            }
                            
                            guard let wallet =  HDWallet(mnemonic: mnemonic, passphrase: "") else { return }
                            
                            self.swapViewModel.swapBNBIGSC(endpoint: .swapBnbToIgsc, wallet: wallet, totpCode: totpCode, amount: amount) { [weak self] result in
                                switch result {
                                case .success(_):
                                    DispatchQueue.main.async {
                                        let currentBalance = Double(self?.bnbCoinBalance ?? 0.0)
                                        UserDefaults.standard.set(currentBalance, forKey: DefaultKeys.lastBNBBalance.rawValue)
                                        self?.getAllCoinBalance()
                                        CommonUtilities.shared.showAlert(message: "Coin swapped successfully 🎉")
                                    }
                                case .failure(let error):
                                    print(error.localizedDescription)
                                }
                            }
                        } catch {
                            DispatchQueue.main.async {
                                print(print("Failed to create web3 instance: \(error)"))
                                CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
                            }
                        }
                    }
                case .failure(let error):
                    print("getWalletAddress API error in CoinPreview VC----",error.localizedDescription)
                }
            }
            
        }
        self.present(vc, animated: true)
    }

    private func setUIMenu() {
        
        let getBackUpAction = UIAction(title: "Show recovery phrase", image: UIImage(systemName: "icloud.and.arrow.down.fill")) { [weak self] _ in
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "BackupMnemonicVC") as? BackupMnemonicVC else { return }
            vc.hidesBottomBarWhenPushed = true
            self?.navigationController?.pushViewController(vc, animated: true)
        }
        
        let backUpAction = UIAction(title: "Restore mnemonic", image: UIImage(systemName: "arrow.trianglehead.counterclockwise.icloud.fill")) { [weak self] _ in
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "RestoreMnemonicVC") as? RestoreMnemonicVC else { return }
            vc.hidesBottomBarWhenPushed = true
            self?.navigationController?.pushViewController(vc, animated: true)
        }
        
        let securityAction = UIAction(title: "Security", image: UIImage(systemName: "qrcode")) { [weak self] _ in
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "SecurityVC") as? SecurityVC else { return }
            vc.hidesBottomBarWhenPushed = true
            self?.navigationController?.pushViewController(vc, animated: true)
        }
        
        
        let menu = UIMenu(title: "Choose option", children: [getBackUpAction,backUpAction,securityAction])
        btnMore.menu = menu
        btnMore.showsMenuAsPrimaryAction = true
        
    }
    
    
    private func checkRegisterUserWallet() {
        if let isWalletRegister = UserDefaults.standard.value(forKey: "isWalletRegister") as? Bool, isWalletRegister == false {
            viewModel.getWalletAddress(userID: String(Store.userDetails?.id ?? 0)) { [weak self] result in
                guard let self = self else { return }
                switch result {
                    
                case .success(_):
                    DispatchQueue.main.async {
                        print("Wallet User already registered-------------")
                        UserDefaults.standard.set(true, forKey: "isWalletRegister")
                        self.getAllCoinBalance()
                    }
                case .failure(_):
                    DispatchQueue.main.async {
                        print("Wallet User not found-------------")
                        self.registerWalletUser()
                    }
                }
            }
        } else {
            self.getAllCoinBalance()
        }
    }
    
    //New user register
   private func registerWalletUser() {
        guard let mnemonic = generateMnemonic() else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Failed to generate mnemonic", comment: ""))
            print("Failed to generate mnemonic")
            return
        }
        
        
        if let address = deriveAddresses(mnemonic: mnemonic) {
            
            //Save mnemonic in keychain
            do {
                try encryptAndStoreMnemonic(mnemonic)
                let encryptedMnemonic = try loadEncryptedMnemonic()
                print("encryptedMnemonic----------",encryptedMnemonic)
                //Register new user
                viewModel.registerWalletUser(ethAddress: address.eth, xrpAddress: address.xrp, solAddress: address.sol, encryptedMnemonic: encryptedMnemonic) { [weak self] response, httpCode in
                    guard let self = self else { return }
                    UserDefaults.standard.set(true, forKey: "isWalletRegister")
                    switch response {
                    case .success(let response) :
                        DispatchQueue.main.async {
                            self.navigateToMnemonic()
                            self.getAllCoinBalance()
                        }
                    case .failure(let error) : print(error.localizedDescription)
                    }
                }
            } catch {
                print("Error storing mnemonic: \(error)")
            }
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Error in derived crypto Addresses", comment: ""))
        }
        
    }
    
    private func navigateToMnemonic() {
        
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let popupVC = stry.instantiateViewController(withIdentifier: "BackupMnemonicPopupVC") as? BackupMnemonicPopupVC else { return }
        popupVC.modalTransitionStyle = .crossDissolve
        popupVC.modalPresentationStyle = .overCurrentContext
        popupVC.callBack = { [weak self] in
            guard let self = self else { return }
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "BackupMnemonicVC") as? BackupMnemonicVC else { return }
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
        self.present(popupVC, animated: true)
    }
    
}

func roundToMax2Decimals(_ value: Double) -> Double {
    return (value * 100).rounded() / 100
}

struct TokenListModel: Codable {
    var coinImg: String?
    var coinName: String?
    var change: String?
    var coinsWalletBalance: String?
    var coinValueInUSD: String?
    var currentRate: String?
    var coinType : coinTypeEnum
}

enum coinTypeEnum : String, Codable {
    case USDT = "USDT"
    case XRP  = "XRP"
    case IGSC = "IGSC"
    case BNB  = "BNB"
    case SOLANA = "SOLANA"
    case ETHEREUM = "ETHEREUM"
}

//MARK:
enum LivePricesURL : String {
    case USDT =  "https://api.lbkex.com/v2/ticker.do?symbol=usdc_usdt"
    case XRP = "https://api.lbkex.com/v2/ticker.do?symbol=xrp_usdt"
    case IGSC = "https://api.lbkex.com/v2/ticker.do?symbol=igsc_usdt"
    case BNB = "https://api.lbkex.com/v2/ticker.do?symbol=bnb_usdt"
    case SOLANA = "https://api.lbkex.com/v2/ticker.do?symbol=sol_usdt"
    case ETHEREUM = "https://api.lbkex.com/v2/ticker.do?symbol=eth_usdt"
}

//"https://api.binance.com/api/v3/ticker/price?symbol=USDCUSDT"
//"https://api.coingecko.com/api/v3/simple/price?ids=tether&vs_currencies=usd"
//https://api.coingecko.com/api/v3/simple/price?ids=tether&vs_currencies=usd&include_24hr_change=true // live price USDT tether with last 24 hour change
//https://api.coingecko.com/api/v3/simple/price?ids=tether&vs_currencies=usd // live price USDT tether
//https://api.lbkex.com/v2/ticker.do?symbol=igsc_usdt // live price igsc
//https://api.lbkex.com/v2/ticker.do?symbol=xrp_usdt // live price xrp
//https://api.lbkex.com/v2/ticker.do?symbol=bnb_usdt // live price bnb



//https://api.dexpaprika.com/networks/solana/tokens/So11111111111111111111111111111111111111112
