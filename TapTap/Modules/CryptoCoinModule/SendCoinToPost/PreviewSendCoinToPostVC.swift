//
//  PreviewSendCoinToPostVC.swift
//  TapTap
//
//  Created by cqlm2 on 20/03/25.
//

import UIKit
import WalletCore

class PreviewSendCoinToPostVC: UIViewController {
    
    
    @IBOutlet weak var fromIGSCBalanceLbl: UILabel!
    @IBOutlet weak var toImgVw: UIImageView!
    @IBOutlet weak var toUserNameLbl: UILabel!
    @IBOutlet weak var sendAmountInUSDLbl: UILabel!
    @IBOutlet weak var sendAmountInCoinLbl: UILabel!
    @IBOutlet weak var totalAmountInUSDLbl: UILabel!
    @IBOutlet weak var googleCodeLbl: UILabel!
    @IBOutlet weak var btnConfirm: UIButton!
    
    var userDataObj : HomeListModelBody?
    var tokenBody   : TokenListModel?
    var coinViewModel = SendCoinViewModel()
    var viewModel = WalletViewModel()
    var otherUserWalletAddress: String?
    var sendAmountInUSD: String?
    var sendAmountInCoin: String?
    var storyId: Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.btnConfirm.alpha = 0.5
        initializeData()
    }
    
    @IBAction func btnEditAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnConfirmAction(_ sender: UIButton) {
        if self.googleCodeLbl.text == NSLocalizedString("Google authenticator code", comment: "") {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please paste your authenticator code", comment: ""))
            return
        }
        
        if let coinAmount = self.sendAmountInCoin?.components(separatedBy: " ").first , let address = self.otherUserWalletAddress, let totpCode = googleCodeLbl.text {
            
            
            do {
                let mnemonic = try loadEncryptedMnemonic()
                
                if mnemonic.isEmpty {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
                    return
                }
                
                
                guard let wallet =  HDWallet(mnemonic: mnemonic, passphrase: "") else { return }
                
                coinViewModel.signERC20Transaction(coin: .IGSC,wallet: wallet, toAddress: address, amount: Double(coinAmount) ?? 0) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let signedTx):
                        self.coinViewModel.sendCoinToUser(coinType: .IGSC, toAddress: address, totpCode: totpCode, amount: coinAmount, signedTx: signedTx) { [weak self] result in
                            guard let self = self else { return }
                            switch result {
                            case .success(_):
                                DispatchQueue.main.async {
                                    if let storyId = self.storyId, storyId != 0 {
                                        self.viewModel.coinToStory(storyId: storyId, coin: (coinAmount))
                                    }
                                    
                                    self.viewModel.sendPushToReceiver(userId: String(self.userDataObj?.userID ?? 0), message: "\(Store.userDetails?.name?.capitalized ?? "") has sent you \((roundToMax2Decimals(Double(coinAmount) ?? 0.0))) \(coinTypeEnum.IGSC.rawValue)")
                                    let stry = UIStoryboard(name: "Payments", bundle: nil)
                                    guard let vc = stry.instantiateViewController(withIdentifier: "TransferSuccessVC") as? TransferSuccessVC else { return }
                                    vc.hidesBottomBarWhenPushed = true
                                    vc.amount = coinAmount
                                    vc.sendTo = self.userDataObj?.username ?? ""
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }
                            case .failure(let error):
                                print("sendCoinToUser error",error.localizedDescription)
                            }
                        }
                    case .failure(let error):
                        print(error.localizedDescription)
                    }
                }
                
                
            } catch {
                self.navigationController?.popViewController(animated: true)
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
                print("xxxx",error.localizedDescription)
                
            }
        }
        
    }
    
    @IBAction func btnPasteCode(_ sender: UIButton) {
        if let stringToPaste = UIPasteboard.general.string {
            self.googleCodeLbl.text = stringToPaste
            self.btnConfirm.alpha = 1.0
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("No content found", comment: ""))
        }
    }
}

extension PreviewSendCoinToPostVC {
    
    fileprivate func initializeData() {
        if let userInfo = self.userDataObj , let coinData = tokenBody {
            self.getUserWalletBalance(userID: userInfo.userID ?? 0)
            self.fromIGSCBalanceLbl.text = "\(coinData.coinsWalletBalance ?? "") available"
            self.toImgVw.imageLoad2(imageUrl: userInfo.userImage ?? "")
            self.toUserNameLbl.text = "To \(userInfo.username ?? appName)"
            self.sendAmountInUSDLbl.text = self.sendAmountInUSD
            self.sendAmountInCoinLbl.text = self.sendAmountInCoin
            let totalAmount = (Double(self.sendAmountInUSD?.replacingOccurrences(of: "$", with:"") ?? "0") ?? 0) + (0.06)
            self.totalAmountInUSDLbl.text = "$\(roundToMax2Decimals(totalAmount))"
        }
    }
    
    fileprivate func getUserWalletBalance(userID:Int){
        //        viewModel.getCoinBalance(userId: userID.description, coinType: .IGSC) { result, httpCode in
        //            switch result {
        //            case .success(let response):
        //                DispatchQueue.main.async {
        //                    self.toIGSCBalanceLbl.text = "Balanced: \(response.igscoinBalance?.description ?? "") IGSC"
        //                }
        //            case .failure(let error): print(error.localizedDescription)
        //            }
        //        }
    }
    
}
