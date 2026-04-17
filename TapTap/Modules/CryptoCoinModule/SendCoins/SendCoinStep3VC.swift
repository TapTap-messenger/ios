//
//  SendCoinStep3VC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit
import WalletCore

class SendCoinStep3VC: UIViewController {
    
    @IBOutlet weak var coinAmountLbl: UILabel!
    @IBOutlet weak var addressLbl: UILabel!
    @IBOutlet weak var googleAuthCodeLbl: UILabel!
    @IBOutlet weak var btnConfirm: UIButton!
    @IBOutlet weak var destinationVw: UIView!
    @IBOutlet weak var destinationTagLbl: UILabel!
    
    var coinAmount: String?
    var destinationTag: String?
    var walletAddress: String?
    var coinType : coinTypeEnum = .BNB
    var viewModel = SendCoinViewModel()
    var totalBalance : String?
    var tokenBody : TokenListModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let coinAmount = self.coinAmount , let address = self.walletAddress {
            self.coinAmountLbl.text = coinAmount
            self.addressLbl.text = address
            if let destinationTag, destinationTag != NSLocalizedString("Tap to paste tag", comment: ""),coinType == .XRP {
                self.destinationTagLbl.text = destinationTag
                self.destinationVw.isHidden = false
            } else {
                self.destinationVw.isHidden = true
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func btnConfirmAction(_ sender: UIButton) {
        
        if self.googleAuthCodeLbl.text == NSLocalizedString("Google authenticator code", comment: "") {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please paste your authenticator code", comment: ""))
            return
        }
        if let coinAmount = self.coinAmount , let address = self.walletAddress,let totpCode = googleAuthCodeLbl.text {
            do {
                let mnemonic = try loadEncryptedMnemonic()
                
                if mnemonic.isEmpty {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
                    return
                }
                
                guard let wallet =  HDWallet(mnemonic: mnemonic, passphrase: "") else { return }
                self.sendCrypto(coinType: self.coinType, wallet: wallet, toAddress: address, coinAmount: coinAmount, totpCode: totpCode)
                
            } catch {
                print("xxxx",error.localizedDescription)
                self.navigationController?.popViewController(animated: true)
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
            }
        }
    }
    
    
    @IBAction func btnPasteCode(_ sender: UIButton) {
        if let stringToPaste = UIPasteboard.general.string, stringToPaste != "" {
            googleAuthCodeLbl.text = stringToPaste
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("No content found", comment: ""))
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEditAmount(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEditAddress(_ sender: UIButton) {
        guard let vc = self.navigationController?.viewControllers.filter({$0 is SendCoinVC}).first else { return }
        self.navigationController?.popToViewController(vc, animated: true)
    }
    
    @IBAction func btnBuyCoin(_ sender: UIButton) {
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
    
}


extension SendCoinStep3VC {
    
    
    private func sendCrypto(coinType:coinTypeEnum,wallet: HDWallet, toAddress: String, coinAmount: String,totpCode: String) {
        switch coinType {
            
        case .USDT, .IGSC:
            self.signAndSendERC20(coinType: coinType,wallet: wallet, toAddress: toAddress, coinAmount: coinAmount, totpCode: totpCode)
        case .XRP:
            self.signAndSendXRP(wallet: wallet, toAddress: toAddress, coinAmount: coinAmount, totpCode: totpCode)
        case .BNB, .ETHEREUM:
            self.signAndSendBNBETH(coinType: coinType,wallet: wallet, toAddress: toAddress, coinAmount: coinAmount, totpCode: totpCode)
        case .SOLANA:
            self.signAndSendSolana(wallet: wallet, toAddress: toAddress, coinAmount: coinAmount, totpCode: totpCode)
        }
    }
    
    
    private func goToSuccessPage(amount: String,address: String) {
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "TransferSuccessVC") as? TransferSuccessVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.amount = amount
        vc.sendTo = address
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    private func signAndSendBNBETH(coinType: coinTypeEnum,wallet: HDWallet, toAddress: String, coinAmount: String,totpCode: String) {
        viewModel.signBNBETHTransaction(coinType: coinType, wallet: wallet, toAddress: toAddress, amount: Double(coinAmount) ?? 0) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let signedTx):
                print(signedTx)
                DispatchQueue.main.async {
                    self.viewModel.sendCoinToUser(coinType: self.coinType, toAddress: toAddress, totpCode: totpCode, amount: coinAmount, signedTx: signedTx) { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .success(_):
                            DispatchQueue.main.async {
                                self.goToSuccessPage(amount: "\(coinAmount)\(coinType.rawValue)", address: toAddress)
                            }
                        case .failure(let error):
                            print("sendCoinToUser error",error.localizedDescription)
                        }
                    }
                }
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    
    private func signAndSendERC20(coinType:coinTypeEnum,wallet: HDWallet, toAddress: String, coinAmount: String,totpCode: String) {
        viewModel.signERC20Transaction(coin:coinType,wallet: wallet, toAddress: toAddress, amount: Double(coinAmount) ?? 0) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let signedTx):
                DispatchQueue.main.async {
                    self.viewModel.sendCoinToUser(coinType: self.coinType, toAddress: toAddress, totpCode: totpCode, amount: coinAmount, signedTx: signedTx) { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .success(_):
                            DispatchQueue.main.async {
                                self.goToSuccessPage(amount: "\(coinAmount)\(coinType.rawValue)", address: toAddress)
                            }
                        case .failure(let error):
                            print("sendCoinToUser error",error.localizedDescription)
                        }
                    }
                }
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    private func signAndSendSolana(wallet: HDWallet, toAddress: String, coinAmount: String,totpCode: String) {
        viewModel.signSOLTransaction(wallet: wallet, toAddress: toAddress, amount: Double(coinAmount) ?? 0) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let signedTx):
                DispatchQueue.main.async {
                    self.viewModel.sendCoinToUser(coinType: self.coinType, toAddress: toAddress, totpCode: totpCode, amount: coinAmount, signedTx: signedTx) { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .success(_):
                            DispatchQueue.main.async {
                                self.goToSuccessPage(amount: "\(coinAmount)\(self.coinType.rawValue)", address: toAddress)
                            }
                        case .failure(let error):
                            print("sendCoinToUser error",error.localizedDescription)
                        }
                    }
                }
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    private func signAndSendXRP(wallet: HDWallet, toAddress: String, coinAmount: String,totpCode: String) {
        viewModel.signXRPTransaction(wallet: wallet, toAddress: toAddress, amount: Double(coinAmount) ?? 0) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let signedTx):
                DispatchQueue.main.async {
                    self.viewModel.sendCoinToUser(coinType: self.coinType, toAddress: toAddress, totpCode: totpCode, amount: coinAmount, signedTx: signedTx) { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .success(_):
                            DispatchQueue.main.async {
                                self.goToSuccessPage(amount: "\(coinAmount)\(self.coinType.rawValue)", address: toAddress)
                            }
                    case .failure(let error):
                        print("sendCoinToUser error",error.localizedDescription)
                    }
                }
                }
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
}
