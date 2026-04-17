//
//  RegisterUserWallerModel.swift
//  TapTap
//
//  Created by cqlm2 on 12/03/25.
//

import Foundation

// MARK: - TokenAuthModel
struct TokenAuthModel: Codable {
    var accessToken, tokenType: String?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}


// MARK: - RegisterUserWallerModel
struct RegisterUserWallerModel: Codable {
    var message, igscoinWallet, usdtWallet, bnbWallet, ethWallet: String?
    var xrpWallet, solWallet, totpSecret, qrCodeEndpoint: String?

    enum CodingKeys: String, CodingKey {
        case message
        case igscoinWallet = "igscoin_wallet"
        case usdtWallet = "usdt_wallet"
        case bnbWallet = "bnb_wallet"
        case xrpWallet = "xrp_wallet"
        case solWallet = "sol_wallet"
        case totpSecret = "totp_secret"
        case ethWallet = "eth_wallet"
        case qrCodeEndpoint = "qr_code_endpoint"
    }
}

// MARK: - GetBalanceModel
struct GetBalanceModel: Codable {
    var igscoinBalance: Double?
    var bnbBalance, usdtBalance, xrpBalance: Double?

    enum CodingKeys: String, CodingKey {
        case igscoinBalance = "igscoin_balance"
        case bnbBalance = "bnb_balance"
        case usdtBalance = "usdt_balance"
        case xrpBalance = "xrp_balance"
    }
}


// MARK: - CheckoutModel
struct CheckoutModel: Codable {
    var checkoutURL: String?

    enum CodingKeys: String, CodingKey {
        case checkoutURL = "checkout_url"
    }
}

// MARK: - USDTBalanceModel
struct USDTBalanceModel: Codable {
    var usdtBalance: Double?
    var bnbBalance : Double?
    var igscoinBalance : Double?
    var xrpBalance : Double?
    var solanabalance: Double?
    var ethBalance: Double?
    
    enum CodingKeys: String, CodingKey {
        case usdtBalance = "usdt_balance"
        case bnbBalance = "bnb_balance"
        case xrpBalance = "xrp_balance"
        case igscoinBalance = "igscoin_balance"
        case solanabalance = "sol_balance"
        case ethBalance = "eth_balance"
    }
}

struct LivePriceModel: Codable {
    
    let msg, result: String?
    let data: [LivePricebody]?
    let errorCode, ts: Int?
    
    enum CodingKeys: String, CodingKey {
        case msg, result, data
        case errorCode = "error_code"
        case ts
    }
    
}



struct LivePricebody: Codable {
    var symbol: String?
    var ticker: Ticker?
    var timestamp: Int?
}

// MARK: - Ticker
struct Ticker: Codable {
    var high, vol, low, change: Double?
    var turnover, latest: Double?
}


// MARK: - WalletAddressModel
struct WalletAddressModel: Codable {
    var igscoinWallet, usdtWallet, bnbWallet: String?
    var xrpWallet, solWallet, ethWallet: String?

    enum CodingKeys: String, CodingKey {
        case solWallet = "sol_wallet"
        case igscoinWallet = "igscoin_wallet"
        case usdtWallet = "usdt_wallet"
        case bnbWallet = "bnb_wallet"
        case xrpWallet = "xrp_wallet"
        case ethWallet = "eth_wallet"
        
    }
    
}


// MARK: - SwapCoinModel
struct SwapCoinModel: Codable {
    var status, transactionHash: String?

    enum CodingKeys: String, CodingKey {
        case status
        case transactionHash = "transaction_hash"
    }
}


// MARK: - TFAModel
struct TFAModel: Codable {
    var message, otpURL: String?

    enum CodingKeys: String, CodingKey {
        case message
        case otpURL = "otp_url"
    }
}

// MARK: - SendCoinModel
struct SendCoinModel: Codable {
    var transactionHash: String?

    enum CodingKeys: String, CodingKey {
        case transactionHash = "tx_hash"
    }
}
