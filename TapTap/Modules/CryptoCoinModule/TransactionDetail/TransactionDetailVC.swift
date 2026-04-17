//
//  TransactionDetailVC.swift
//  TapTap
//
//  Created by cqlm2 on 12/03/25.
//

import UIKit

class TransactionDetailVC: UIViewController {
    
    @IBOutlet weak var sentReceiveLbl: UILabel!
    @IBOutlet weak var sentValueLbl: UILabel!
    @IBOutlet weak var rateLbl: UILabel!
    @IBOutlet weak var personalNoteLbl: UILabel!
    @IBOutlet weak var timeStampLbl: UILabel!
    @IBOutlet weak var sentToLbl: UILabel!
    @IBOutlet weak var transactionIDLbl: UILabel!
    @IBOutlet weak var currentRateLbl: UILabel!
    @IBOutlet weak var previousRateLbl: UILabel!
    @IBOutlet weak var transactionHashLbl: UILabel!
    @IBOutlet weak var toFromLbl: UILabel!
    
    var bnbHistoryBody: BnbHistoryBody?
    var usdtHistoryBody: UsdtHistoryBody?
    var xrpHistoryBody: XrpHistoryBody?
    var solHistoryBody: SolHistoryBody?
    var ethHistoryBody: EthHistoryBody?
    var coinType: coinTypeEnum = .USDT
    var myWalletAddress: String?
    var currentPrice : String?
    var solIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        switch self.coinType {
        case .USDT:
            self.setDataUSDTIGSC()
        case .XRP:
            self.setDataXRP()
        case .IGSC:
            self.setDataUSDTIGSC()
        case .BNB:
            self.setDataBNB()
        case .SOLANA:
            self.setDataSolana()
        case .ETHEREUM:
            self.setDataETH()
        }
    }
    

    @IBAction func btnBack(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }

}

extension TransactionDetailVC {
    
    private func setDataBNB() {
        if let dataBody = self.bnbHistoryBody {
            let isoDate = Double(dataBody.timeStamp ?? "0") ?? 0
            timeStampLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
            transactionHashLbl.text = dataBody.hash ?? ""
            let bnb = (dataBody.value ?? "0.0")
            let dividedVal = convertWeiToBNB(weiString: bnb)
            sentValueLbl.text = "\(dividedVal) \(self.coinType.rawValue)"

            transactionIDLbl.text = dataBody.transactionIndex ?? ""
            currentRateLbl.text = self.currentPrice ?? "$0"
        
            if dataBody.from?.capitalized == myWalletAddress?.capitalized {
                sentReceiveLbl.text = NSLocalizedString("Sent", comment: "")
                toFromLbl.text = NSLocalizedString("Sent to", comment: "")
                sentToLbl.text = dataBody.to ?? ""
            } else {
                sentReceiveLbl.text = NSLocalizedString("Received", comment: "")
                toFromLbl.text = NSLocalizedString("Received from", comment: "")
                sentToLbl.text = dataBody.from ?? ""
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    
    private func setDataETH() {
        if let dataBody = self.ethHistoryBody {
            let isoDate = Double(dataBody.timeStamp ?? "0") ?? 0
            timeStampLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
            transactionHashLbl.text = dataBody.hash ?? ""
            let ethValue = (dataBody.value ?? "0.0")
            let dividedVal = convertWeiToBNB(weiString: ethValue)
            sentValueLbl.text = "\(dividedVal) \(self.coinType.rawValue)"

            transactionIDLbl.text = dataBody.transactionIndex ?? ""
            currentRateLbl.text = self.currentPrice ?? "$0"
            if dataBody.from?.capitalized == myWalletAddress?.capitalized {
                sentReceiveLbl.text = NSLocalizedString("Sent", comment: "")
                toFromLbl.text = NSLocalizedString("Sent to", comment: "")
                sentToLbl.text = dataBody.to ?? ""
            } else {
                sentReceiveLbl.text = NSLocalizedString("Received", comment: "")
                toFromLbl.text = NSLocalizedString("Received from", comment: "")
                sentToLbl.text = dataBody.from ?? ""
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    
    private func setDataXRP() {
        if let dataBody = xrpHistoryBody {
            let isoDate = Double(dataBody.txJSON?.date ?? 0)
            transactionHashLbl.text = dataBody.hash ?? ""
            timeStampLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
            let xrp = Double(dataBody.meta?.deliveredAmount ?? "0.0") ?? 0.0
            let dividedVal = xrp / 1000000
            sentValueLbl.text = "\(String(format: "%.6f", dividedVal)) \(coinType.rawValue)"
            currentRateLbl.text = self.currentPrice ?? "$0"
            transactionIDLbl.text = dataBody.txJSON?.txnSignature ?? ""
            if dataBody.txJSON?.account?.capitalized == myWalletAddress?.capitalized {
                sentReceiveLbl.text = NSLocalizedString("Sent", comment: "")
                toFromLbl.text = NSLocalizedString("Sent to", comment: "")
                sentToLbl.text =  dataBody.txJSON?.destination ?? ""
            } else {
                sentReceiveLbl.text = NSLocalizedString("Received", comment: "")
                toFromLbl.text = NSLocalizedString("Received from", comment: "")
                sentToLbl.text = dataBody.txJSON?.account ?? ""
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func setDataUSDTIGSC() {
        if let dataBody = self.usdtHistoryBody {
            let isoDate = Double(dataBody.timeStamp ?? "0") ?? 0
            timeStampLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
            transactionHashLbl.text = dataBody.hash ?? ""
            if let value = Double(dataBody.value ?? "0"), let tokenDecimal = Int(dataBody.tokenDecimal ?? "0")  {
                let amount = value / pow(10.0, Double(tokenDecimal))
                sentValueLbl.text = "\(amount.description) \(coinType.rawValue)"
            } else {
                sentValueLbl.text = "-"
            }
            currentRateLbl.text = self.currentPrice ?? "$0"
            transactionIDLbl.text = dataBody.transactionIndex ?? ""
            
            if dataBody.from?.capitalized == myWalletAddress?.capitalized {
                sentToLbl.text = dataBody.to ?? ""
                toFromLbl.text = NSLocalizedString("Sent to", comment: "")
                sentReceiveLbl.text = NSLocalizedString("Sent", comment: "")
            } else {
                sentToLbl.text = dataBody.from ?? ""
                toFromLbl.text = NSLocalizedString("Received from", comment: "")
                sentReceiveLbl.text = NSLocalizedString("Received", comment: "")
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func setDataSolana() {
        if let dataBody = self.solHistoryBody {
            let isoDate = Double(dataBody.blockTime ?? 0)
            timeStampLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
            transactionHashLbl.text = dataBody.transaction?.message?.recentBlockhash ?? ""
            currentRateLbl.text = self.currentPrice ?? "$0"
            
            if (dataBody.transaction?.signatures?.count ?? 0) > 0 {
                transactionIDLbl.text = dataBody.transaction?.signatures?.first ?? ""
            }else {
                transactionIDLbl.text = "-"
            }
            
            guard let instructions = dataBody.transaction?.message?.instructions, solIndex < instructions.count else {
                self.navigationController?.popViewController(animated: true)
                return
            }
            
            let data = instructions[solIndex]
            let sol = data.parsed?.info?.lamports ?? 0.0
            let dividedVal = sol / 1000000000
            sentValueLbl.text = "\(String(format: "%.9f", dividedVal)) \(coinType.rawValue.prefix(3))"
            if data.parsed?.info?.source?.capitalized == myWalletAddress?.capitalized {
                sentToLbl.text = data.parsed?.info?.destination ?? ""
                sentReceiveLbl.text = NSLocalizedString("Sent", comment: "")
                toFromLbl.text = NSLocalizedString("Sent to", comment: "")
            } else {
                sentToLbl.text = data.parsed?.info?.source ?? ""
                toFromLbl.text = NSLocalizedString("Received from", comment: "")
                sentReceiveLbl.text = NSLocalizedString("Received", comment: "")
            }
        }else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
}
