//
//  CoinPreviewHistoryTVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit
import Foundation

class CoinPreviewHistoryTVC: UITableViewCell {

    @IBOutlet weak var iconVw: UIImageView!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var statuslbl: UILabel!
    @IBOutlet weak var sentReceivelbl: UILabel!
    @IBOutlet weak var amountLbl: UILabel!

    var myWalletAddress: String?
    var coinType = coinTypeEnum.USDT
    
    func setDataBNB(dataBody:BnbHistoryBody?,myWalletAddress: String,coinType:coinTypeEnum) {
        let isoDate = Double(dataBody?.timeStamp ?? "0") ?? 0
        timeLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
        let bnb = (dataBody?.value ?? "0.0")
        let dividedVal = convertWeiToBNB(weiString: bnb)
        amountLbl.text = "\(dividedVal) \(coinType.rawValue)"
        //amountLbl.text = "\(dataBody?.value ?? "") \(coinType.rawValue)"
        let status = (dataBody?.txreceiptStatus == "1" && dataBody?.isError == "0") ? NSLocalizedString("Confirmed", comment: "") : NSLocalizedString("Cancelled", comment: "")
        statuslbl.textColor = dataBody?.txreceiptStatus == "1" ? AppColors.parrotColor.value : UIColor.red
        statuslbl.text = status
        
        
        if dataBody?.functionName?.contains("swap") == true {
            
            if dataBody?.functionName?.contains("swapExactETHForTokens") == true {
                iconVw.image = UIImage(named: "history_sentIcon")
                sentReceivelbl.text = "\(NSLocalizedString("Sent", comment: "")) \(coinType.rawValue)"
            } else if dataBody?.functionName?.contains("swapExactTokensForETH") == true {
                iconVw.image = UIImage(named: "history_receiveIcon")
                sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue)"
            } else {
                iconVw.image = UIImage(named: "placeholder 1")
                sentReceivelbl.text = "\(NSLocalizedString("UnKnown", comment: "")) \(coinType.rawValue)"
            }
            
        } else if dataBody?.functionName?.contains("approve") == true {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue)"
        } else if dataBody?.from?.capitalized == myWalletAddress.capitalized {
            iconVw.image = UIImage(named: "history_sentIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Sent", comment: "")) \(coinType.rawValue)"
        } else {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue)"
        }
        
    }

    
    func setDataEth(dataBody:EthHistoryBody?,myWalletAddress: String,coinType:coinTypeEnum) {
        let isoDate = Double(dataBody?.timeStamp ?? "0") ?? 0
        timeLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
        let ethVal = (dataBody?.value ?? "0.0")
        let dividedVal = convertWeiToBNB(weiString: ethVal)
        amountLbl.text = "\(dividedVal) \(coinType.rawValue.prefix(3))"
        let status = (dataBody?.txreceiptStatus == "1" && dataBody?.isError == "0") ? NSLocalizedString("Confirmed", comment: "") : NSLocalizedString("Cancelled", comment: "")
        statuslbl.textColor = dataBody?.txreceiptStatus == "1" ? AppColors.parrotColor.value : UIColor.red
        statuslbl.text = status
        if dataBody?.functionName?.contains("approve") == true {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue.prefix(3))"
        } else if dataBody?.from?.capitalized == myWalletAddress.capitalized {
            iconVw.image = UIImage(named: "history_sentIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Sent", comment: "")) \(coinType.rawValue.prefix(3))"
        } else {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue.prefix(3))"
        }
        
    }
    
    
    func setDataXRP(dataBody:XrpHistoryBody?,myWalletAddress: String,coinType:coinTypeEnum) {
        let isoDate = Double(dataBody?.txJSON?.date ?? 0)
        timeLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
        let xrp = Double(dataBody?.meta?.deliveredAmount ?? "0.0") ?? 0.0
        let dividedVal = xrp / 1000000
        amountLbl.text = "\(String(format: "%.6f", dividedVal)) \(coinType.rawValue)"
        
        let status = (dataBody?.meta?.transactionResult == "tesSUCCESS") ? NSLocalizedString("Confirmed", comment: "") : NSLocalizedString("Cancelled", comment: "")
        statuslbl.textColor = (dataBody?.meta?.transactionResult == "tesSUCCESS") ? AppColors.parrotColor.value : UIColor.red
        statuslbl.text = status
        if dataBody?.txJSON?.account?.capitalized == myWalletAddress.capitalized {
            iconVw.image = UIImage(named: "history_sentIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Sent", comment: "")) \(coinType.rawValue)"
        } else {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue)"
        }
    }
    
    
    
    
    func setDataSOLANA(isoDate:Int,error: String?,solInstruction:SolInstruction?,myWalletAddress: String,coinType:coinTypeEnum) {
        let date = Double(isoDate)
        timeLbl.text = "\(getDateTimeForTransaction(timestamp: date))"
        if error == nil {
            statuslbl.text = NSLocalizedString("Confirmed", comment: "")
            statuslbl.textColor = AppColors.parrotColor.value
        } else {
            statuslbl.text = NSLocalizedString("Cancelled", comment: "")
            statuslbl.textColor = UIColor.red
        }
        
        let sol = solInstruction?.parsed?.info?.lamports ?? 0.0
        let dividedVal = sol / 1000000000
        amountLbl.text = "\(String(format: "%.9f", dividedVal)) \(coinType.rawValue.prefix(3))"
        
        if solInstruction?.parsed?.info?.source?.capitalized == myWalletAddress.capitalized {
            iconVw.image = UIImage(named: "history_sentIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Sent", comment: "")) \(coinType.rawValue)"
        } else {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue)"
        }
    }
    
    
    func setDataUSDT(dataBody:UsdtHistoryBody?,myWalletAddress: String,coinType:coinTypeEnum) {
        let isoDate = Double(dataBody?.timeStamp ?? "0") ?? 0
        timeLbl.text = "\(getDateTimeForTransaction(timestamp: isoDate))"
        if let value = Double(dataBody?.value ?? "0"), let tokenDecimal = Int(dataBody?.tokenDecimal ?? "0")  {
            let amount = value / pow(10.0, Double(tokenDecimal))
            amountLbl.text = "\(amount.description) \(coinType.rawValue)"
        } else {
            amountLbl.text = "-"
        }
        
        if let blockNumber = dataBody?.blockNumber, blockNumber != "" , let confirmations = Int(dataBody?.confirmations ?? "0"), confirmations > 0 {
            statuslbl.textColor = AppColors.parrotColor.value
            statuslbl.text = NSLocalizedString("Confirmed", comment: "")
        } else {
            statuslbl.textColor = UIColor.red
            statuslbl.text = NSLocalizedString("Cancelled", comment: "")
        }
        
        
        if dataBody?.from?.capitalized == myWalletAddress.capitalized {
            iconVw.image = UIImage(named: "history_sentIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Sent", comment: "")) \(coinType.rawValue)"
        } else {
            iconVw.image = UIImage(named: "history_receiveIcon")
            sentReceivelbl.text = "\(NSLocalizedString("Received", comment: "")) \(coinType.rawValue)"
        }
    }
    
    
    
}

func convertWeiToBNB(weiString: String) -> String {
    guard let wei = Decimal(string: weiString) else {
        return "0"
    }
    
    // Proper way to create 10^18 as Decimal
    let divisor = Decimal(string: "1000000000000000000")! // 10^18
    
    let bnb = wei / divisor
    
    let formatter = NumberFormatter()
    formatter.minimumFractionDigits = 6
    formatter.maximumFractionDigits = 18
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "en_US_POSIX")
    
    return formatter.string(for: bnb) ?? "\(bnb)"
}
