//
//  TransactionHistoryModel.swift
//  TapTap
//
//  Created by cqlm2 on 17/04/25.
//

import Foundation
import SwiftData

// MARK: - TransactionHistoryModel
struct TransactionHistoryModel: Codable {
    var bnbHistory: [BnbHistoryBody]?
    var xrpHistory: [XrpHistoryBody]?
    var usdtHistory, igscHistory: [UsdtHistoryBody]?
    var solHistory: [SolHistoryBody]?
    var ethHistory: [EthHistoryBody]?
    
    enum CodingKeys: String, CodingKey {
        case bnbHistory = "bnb_history"
        case usdtHistory = "usdt_history"
        case xrpHistory = "xrp_history"
        case igscHistory = "igsc_history"
        case solHistory = "sol_history"
        case ethHistory = "eth_history"
    }
}

// MARK: - BnbHistory
struct BnbHistoryBody: Codable {
    var blockNumber, blockHash, timeStamp, hash: String?
    var nonce, transactionIndex, from, to: String?
    var value, gas, gasPrice, input: String?
    var methodID, functionName, contractAddress, cumulativeGasUsed: String?
    var txreceiptStatus, gasUsed, confirmations, isError: String?
    
    enum CodingKeys: String, CodingKey {
        case blockNumber, blockHash, timeStamp, hash, nonce, transactionIndex, from, to, value, gas, gasPrice, input
        case methodID = "methodId"
        case functionName, contractAddress, cumulativeGasUsed
        case txreceiptStatus = "txreceipt_status"
        case gasUsed, confirmations, isError
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.blockNumber = try container.decodeIfPresent(String.self, forKey: .blockNumber)
        self.blockHash = try container.decodeIfPresent(String.self, forKey: .blockHash)
        self.timeStamp = try container.decodeIfPresent(String.self, forKey: .timeStamp)
        self.hash = try container.decodeIfPresent(String.self, forKey: .hash)
        self.nonce = try container.decodeIfPresent(String.self, forKey: .nonce)
        self.transactionIndex = try container.decodeIfPresent(String.self, forKey: .transactionIndex)
        self.from = try container.decodeIfPresent(String.self, forKey: .from)
        self.to = try container.decodeIfPresent(String.self, forKey: .to)
        self.value = try container.decodeIfPresent(String.self, forKey: .value)
        self.gas = try container.decodeIfPresent(String.self, forKey: .gas)
        self.gasPrice = try container.decodeIfPresent(String.self, forKey: .gasPrice)
        self.input = try container.decodeIfPresent(String.self, forKey: .input)
        self.methodID = try container.decodeIfPresent(String.self, forKey: .methodID)
        self.functionName = try container.decodeIfPresent(String.self, forKey: .functionName)
        self.contractAddress = try container.decodeIfPresent(String.self, forKey: .contractAddress)
        self.cumulativeGasUsed = try container.decodeIfPresent(String.self, forKey: .cumulativeGasUsed)
        self.txreceiptStatus = try container.decodeIfPresent(String.self, forKey: .txreceiptStatus)
        self.gasUsed = try container.decodeIfPresent(String.self, forKey: .gasUsed)
        self.confirmations = try container.decodeIfPresent(String.self, forKey: .confirmations)
        self.isError = try container.decodeIfPresent(String.self, forKey: .isError)
    }
}

// MARK: - UsdtHistory
struct UsdtHistoryBody: Codable {
    var blockNumber, timeStamp, hash, nonce: String?
    var blockHash, from, contractAddress, to: String?
    var value, tokenName, tokenSymbol, tokenDecimal: String?
    var transactionIndex, gas, gasPrice, gasUsed: String?
    var cumulativeGasUsed, input, confirmations: String?
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.blockNumber = try container.decodeIfPresent(String.self, forKey: .blockNumber)
        self.timeStamp = try container.decodeIfPresent(String.self, forKey: .timeStamp)
        self.hash = try container.decodeIfPresent(String.self, forKey: .hash)
        self.nonce = try container.decodeIfPresent(String.self, forKey: .nonce)
        self.blockHash = try container.decodeIfPresent(String.self, forKey: .blockHash)
        self.from = try container.decodeIfPresent(String.self, forKey: .from)
        self.contractAddress = try container.decodeIfPresent(String.self, forKey: .contractAddress)
        self.to = try container.decodeIfPresent(String.self, forKey: .to)
        self.value = try container.decodeIfPresent(String.self, forKey: .value)
        self.tokenName = try container.decodeIfPresent(String.self, forKey: .tokenName)
        self.tokenSymbol = try container.decodeIfPresent(String.self, forKey: .tokenSymbol)
        self.tokenDecimal = try container.decodeIfPresent(String.self, forKey: .tokenDecimal)
        self.transactionIndex = try container.decodeIfPresent(String.self, forKey: .transactionIndex)
        self.gas = try container.decodeIfPresent(String.self, forKey: .gas)
        self.gasPrice = try container.decodeIfPresent(String.self, forKey: .gasPrice)
        self.gasUsed = try container.decodeIfPresent(String.self, forKey: .gasUsed)
        self.cumulativeGasUsed = try container.decodeIfPresent(String.self, forKey: .cumulativeGasUsed)
        self.input = try container.decodeIfPresent(String.self, forKey: .input)
        self.confirmations = try container.decodeIfPresent(String.self, forKey: .confirmations)
    }
}

// MARK: - XrpHistory
struct XrpHistoryBody: Codable {
    var meta: Meta?
    var txJSON: TxJSON?
    var hash: String?
    
    enum CodingKeys: String, CodingKey {
        case meta, hash
        case txJSON = "tx_json"
        
    }
}

// MARK: - Meta
struct Meta: Codable {
    
    var transactionResult, deliveredAmount: String?
    
    enum CodingKeys: String, CodingKey {
        case transactionResult = "TransactionResult"
        case deliveredAmount = "delivered_amount"
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.transactionResult = try container.decodeIfPresent(String.self, forKey: .transactionResult)
        if let deliveredAmount = try? container.decodeIfPresent(String.self, forKey: .deliveredAmount) {
            self.deliveredAmount = deliveredAmount
        } else if let deliveredAmountInt = try? container.decodeIfPresent(Int.self, forKey: .deliveredAmount) {
            self.deliveredAmount = deliveredAmountInt.description
        } else if let deliveredAmountDouble = try? container.decodeIfPresent(Double.self, forKey: .deliveredAmount) {
            self.deliveredAmount = deliveredAmountDouble.description
        }
        
    }
    
}


// MARK: - TxJSON
struct TxJSON: Codable {
    var account, deliverMax, destination, fee: String?
    var flags, lastLedgerSequence, sequence: Int?
    var signingPubKey, transactionType, txnSignature: String?
    var ledgerIndex, date: Int?
    
    enum CodingKeys: String, CodingKey {
        case account = "Account"
        case deliverMax = "DeliverMax"
        case destination = "Destination"
        case fee = "Fee"
        case flags = "Flags"
        case lastLedgerSequence = "LastLedgerSequence"
        case sequence = "Sequence"
        case signingPubKey = "SigningPubKey"
        case transactionType = "TransactionType"
        case txnSignature = "TxnSignature"
        case ledgerIndex = "ledger_index"
        case date
    }
    
}


// MARK: - SolHistoryBody
struct SolHistoryBody: Codable {
    var blockTime: Int?
    var meta: SolMeta?
    var slot: Int?
    var transaction: SolTransaction?
}
struct SolMeta: Codable {
    var computeUnitsConsumed: Int?
    var err: String?
    var fee: Int?
    var innerInstructions: [String]?
    var logMessages: [String]?
    var postBalances: [Int]?
    var postTokenBalances: [String]?
    var preBalances: [Int]?
    var preTokenBalances: [String]?
    var rewards: [String]?
    var status: SolStatus?
}

struct SolStatus: Codable {
    var ok: String?

    enum CodingKeys: String, CodingKey {
        case ok = "Ok"
    }
}

struct SolTransaction: Codable {
    var message: SolMessage?
    var signatures: [String]?
}

struct SolMessage: Codable {
    var accountKeys: [SolAccountKey]?
    var instructions: [SolInstruction]?
    var recentBlockhash: String?
}

struct SolAccountKey: Codable {
    var pubkey: String?
    var signer: Bool?
    var source: String?
    var writable: Bool?
}

struct SolInstruction: Codable {
    var parsed: SolParsed?
    var program: String?
    var programId: String?
    var stackHeight: Int?
}

struct SolParsed: Codable {
    var info: SolInfo?
    var type: String?
}

struct SolInfo: Codable {
    var destination: String?
    var lamports: Double?
    var source: String?
}

// MARK: - EthHistoryBody
struct EthHistoryBody: Codable {
    var blockNumber, blockHash, timeStamp, hash: String?
        var nonce, transactionIndex, from, to: String?
        var value, gas, gasPrice, input: String?
        var methodID, functionName, contractAddress, cumulativeGasUsed: String?
        var txreceiptStatus, gasUsed, confirmations, isError: String?

        enum CodingKeys: String, CodingKey {
            case blockNumber, blockHash, timeStamp, hash, nonce, transactionIndex, from, to, value, gas, gasPrice, input
            case methodID = "methodId"
            case functionName, contractAddress, cumulativeGasUsed
            case txreceiptStatus = "txreceipt_status"
            case gasUsed, confirmations, isError
        }
}

// MARK: - ExchangeEnabledModel
struct ExchangeEnabledModel: Codable {
    var p2PTransfersEnabled, exchangeEnabled: Bool?
    var countryEvaluated, platform, reason: String?

    enum CodingKeys: String, CodingKey {
        case p2PTransfersEnabled = "p2pTransfersEnabled"
        case exchangeEnabled, countryEvaluated, platform, reason
    }
}
