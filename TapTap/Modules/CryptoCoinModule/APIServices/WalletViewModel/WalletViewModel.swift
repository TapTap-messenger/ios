//
//  WalletViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import Foundation


class WalletViewModel : NSObject {
    
    //MARK: Register New User's Wallet
    func registerWalletUser(ethAddress: String,xrpAddress: String,solAddress: String,encryptedMnemonic: String,onSuccess: @escaping ((Result<RegisterUserWallerModel,Error>, Int) -> ())) {
        
        let params = ["user_id": String(Store.userDetails?.id ?? 0),"eth_address": ethAddress,"xrp_address": xrpAddress,"sol_address": solAddress,"encrypted_mnemonic":encryptedMnemonic]
        WalletServices.service(.register, queryParams: params, service: .post, sendAsRawBody: true) { (data, httpCode) in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(RegisterUserWallerModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.register error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Get all coin balance API
    func getAllCoinBalanceAPI(onSuccess:@escaping ((Result<GetBalanceModel,Error>,Int)->())) {
        let params = ["user_id": String(Store.userDetails?.id ?? 0)]
        
        WalletServices.service(.getBalance,queryParams: params,service: .get,showHud: false) { (data, httpCode) in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(GetBalanceModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print("getBalance API code error---",stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.getBalance error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Buy Coin API
    func buyCoin(walletAddress: String, amount: Float, cryptoCurrency: String, onSuccess: @escaping ((Result<CheckoutModel, Error>, Int) -> Void)) {
      //  let params : parameter = ["wallet_address": walletAddress,"amount": amount,"crypto_currency": cryptoCurrency]
        var params : parameter = ["crypto": cryptoCurrency, "fiatAmount": amount, "fiatCurrency": "USD"]
        
        if cryptoCurrency == "USDT" {
            params["network"] = "ETH"
        }
        
        // transak/checkout?crypto=USDT&network=ETH&fiatAmount=100&fiatCurrency=USD
                
        WalletServices.service(.checkout, queryParams: params) { (data, httpCode) in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(CheckoutModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.checkout error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Swap IGSC to BNB
    func swapIGSCToBNB(userWallet: String, igscAmount: String, onSuccess: @escaping ((Result<SwapCoinModel,Error>,Int)->())) {
        let params : parameter = ["user_wallet": userWallet,"igsc_amount": igscAmount]
        WalletServices.service(.swapIgscToBnb,queryParams: params,service: .post,sendAsRawBody: true) { (data, httpCode) in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(SwapCoinModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        if stringData.uppercased().contains("insufficient".uppercased()){
                            CommonUtilities.shared.showAlert(message: "Not enough coins, Please buy more coins to continue the process")
                        } else {
                            CommonUtilities.shared.showAlert(message: stringData)
                        }
                        
                        
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.checkout error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Swap BNB to IGSC
    func swapBNBToIGSC(userWallet: String, bnbAmount: String, onSuccess: @escaping ((Result<SwapCoinModel, Error>, Int) -> ())) {
        let params : parameter = ["user_wallet": userWallet,"bnb_amount": bnbAmount]
        WalletServices.service(.swapBnbToIgsc, queryParams: params, service: .post, sendAsRawBody: true) { (data, httpCode) in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(SwapCoinModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        if stringData.uppercased().contains("insufficient".uppercased()){
                            CommonUtilities.shared.showAlert(message: "Not enough coins, Please buy more coins to continue the process")
                        } else {
                            CommonUtilities.shared.showAlert(message: stringData)
                        }
                        
                        
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.checkout error---", err.localizedDescription)
            }
        }
    }
    
    //MARK: Get Balance USDT
    func getCoinBalance(userId: String = (Store.userDetails?.id ?? 0).description, coinType: coinTypeEnum, onSuccess: @escaping ((Result<USDTBalanceModel, Error>, Int) -> ())) {
        let params = ["user_id": userId]
        
        let endPoint = coinType == .IGSC ? walletAPIEndPoint.getIGSCBalance : coinType == .BNB ? walletAPIEndPoint.getBNBBalance : coinType == .USDT ? walletAPIEndPoint.getUSDTBalance : coinType == .XRP ? walletAPIEndPoint.getXRPBalance : coinType == .SOLANA ? walletAPIEndPoint.getSOLBalance : walletAPIEndPoint.getETHBalance
        
        WalletServices.service(endPoint, queryParams: params, service: .get, showHud: false) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(USDTBalanceModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print("API Balance error---",stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.Balance error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Get USDT (tether) live Price And Change
    func getCoinLivePrice(url: String, onSuccess: @escaping ((Result<LivePriceModel, Error>, Int) -> ())) {
        
        WalletServices.service(apiUrl: url, .noEndPoint, service: .get, showHud: false) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(LivePriceModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print(url,"error--------", stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error), httpCode)
                }
            } catch let err {
                onSuccess(.failure(err), httpCode)
                print("WalletServices.Balance error---", err.localizedDescription)
            }
        }
    }
    
    //MARK: Get wallet Address API
    func getWalletAddress(userID: String, showLoader: Bool = false, onSuccess: @escaping ((Result<WalletAddressModel, Error>)->())) {
        let params = ["user_id": userID]
        WalletServices.service(.getWalletAddresses, queryParams: params ,service: .get, showHud: showLoader) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(WalletAddressModel.self, from: data)
                    onSuccess(.success(model))
                } else if httpCode == 403 {
                    
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print("getWalletAddresses model error", stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch let err {
                onSuccess(.failure(err))
                print("WalletServices.Balance error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Get wallet Address API for other user
    func getWalletAddressOther(userID: String, showLoader: Bool = false, onSuccess: @escaping ((Result<WalletAddressModel, Error>) -> ())) {
        let params = ["user_id": userID]
        WalletServices.service(.getUserWalletAddress, queryParams: params, service: .get, showHud: showLoader) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(WalletAddressModel.self, from: data)
                    onSuccess(.success(model))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print("getWalletAddresses model error",stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch let err {
                onSuccess(.failure(err))
                print("WalletServices.Balance error---",err.localizedDescription)
            }
        }
    }
    
    // MARK: Get Transaction History
    func getTransactionHistory(coinType: coinTypeEnum,onSuccess: @escaping ((Result<TransactionHistoryModel,Error>,Int)->())) {
        let params = ["user_id": (Store.userDetails?.id ?? 0)] //3744
        let endPoint = coinType == .IGSC ? walletAPIEndPoint.getIGSCHistory : coinType == .BNB ? walletAPIEndPoint.getBNBHistory : coinType == .USDT ? walletAPIEndPoint.getUSDTHistory :  coinType == .XRP ? walletAPIEndPoint.getXRPHistory : coinType == .SOLANA ? walletAPIEndPoint.getSolHistory : walletAPIEndPoint.getEthHistory
        
        WalletServices.service(endPoint, queryParams: params, service: .get, showHud: false) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(TransactionHistoryModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print("History API error",stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.TransactionHistory error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Enable 2FA API
    func enable2FA(onSuccess: @escaping ((Result<TFAModel, Error>, Int) -> ())){
        let params = ["user_id": String(Store.userDetails?.id ?? 0)]
        WalletServices.service(.enable2fa, queryParams: params, service: .post) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(TFAModel.self, from: data)
                    onSuccess(.success(model),httpCode)
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error),httpCode)
                }
            } catch let err {
                onSuccess(.failure(err),httpCode)
                print("WalletServices.enable2FA error---",err.localizedDescription)
            }
        }
    }
    
    func exchangeEnableAPI(storefront: String, onSuccess:@escaping ((Result<ExchangeEnabledModel ,Error>)->())) {
        let params = ["platform": "ios", "storefront": storefront]
        WalletServices.service(.exchangeEnabled, queryParams: params, service: .get, showHud: true) { data, httpCode in
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(ExchangeEnabledModel.self, from: data)
                    onSuccess(.success(model))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        print("exchangeEnableAPI error--------",stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch let err {
                onSuccess(.failure(err))
                print("WalletServices.Balance error---",err.localizedDescription)
            }
        }
    }
    
    //MARK: Send push to Receiver
    //Type 1 for crypto 2 for chat
    func sendPushToReceiver(userId: String, message: String,type: String = "1",showLoader: Bool = true) {
        let params : parameter = ["userId": userId, "title": message, "type": type]
        WebService.service(.sendCoinPush,param: params,service: .post,showHud: showLoader) { (model:NewCommonModel, data, json ) in
        }
    }
    
    func coinToStory(storyId: Int, coin: String) {
        let params : parameter = ["storyId": storyId, "coins": coin]
        WebService.service(.storySendCoin,param: params,service: .post) { (model:NewCommonModel, data, json ) in
        }
    }

    
    
}

extension URLSession {
    func synchronousDataTask(with request: URLRequest) throws -> (Data, URLResponse) {
        var data: Data?
        var response: URLResponse?
        var error: Error?
        
        let semaphore = DispatchSemaphore(value: 0)
        
        let task = self.dataTask(with: request) {
            data = $0
            response = $1
            error = $2
            semaphore.signal()
        }
        
        task.resume()
        semaphore.wait()
        
        if let error = error {
            throw error
        }
        
        return (data ?? Data(), response ?? URLResponse())
    }
}
