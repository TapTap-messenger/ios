//
//  CryptoSwap.swift
//  TapTap
//
//  Created by cqlm2 on 10/06/25.
//

import Foundation
import web3swift
import WalletCore
import BigInt

final class CryptoSwapViewModel  {
    
    let viewModel = SendCoinViewModel()
    var nonce : String? = "6"
    var gasPrice : String? = "100000000"
    
    
    func swapBNBIGSC(endpoint: walletAPIEndPoint,
                       wallet: HDWallet,
                       totpCode: String,
                       amount: String,
                       completion: @escaping (Result<String, Error>) -> Void) {

            self.performSwapLogic(endpoint: endpoint,
                             wallet: wallet,
                             totpCode: totpCode,
                             amount: amount,
                             completion: completion)
        
    }

    
    private func performSwapLogic(endpoint: walletAPIEndPoint,
                                  wallet: HDWallet,
                                  totpCode: String,
                                  amount: String,
                                  completion: @escaping (Result<String, Error>) -> Void) {
        do {
            // Setup
            let formattedWBNB = AppConstant.WBNB_ADDRESS.rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let formattedIGSC = AppConstant.IGSC_CONTRACT_ADDRESS.rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let formattedRouter = AppConstant.PANCAKE_ROUTER_ADDRESS.rawValue.trimmingCharacters(in: .whitespacesAndNewlines)

            guard formattedWBNB.count == 42, formattedIGSC.count == 42, formattedRouter.count == 42 else {
                throw NSError(domain: "Address", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid address length"])
            }

            let web3 = try Web3.new(URL(string: "https://bsc-dataseed.binance.org/")!)

            let privateKey = wallet.getKeyForCoin(coin: .ethereum)
            let pkData = privateKey.data
            let password = "\(appName)\(amount)"

            guard let keystore = try EthereumKeystoreV3(privateKey: pkData, password: password) else {
                completion(.failure(CryptoError.emptyResponse))
                return
            }

            let keystoreManager = KeystoreManager([keystore])
            web3.addKeystoreManager(keystoreManager)
            guard let fromAddress = keystoreManager.addresses?.first?.address else { return }
            
            
            guard let wbnbAddress = EthereumAddress(formattedWBNB),
                  let igscAddress = EthereumAddress(formattedIGSC),
                  let routerAddress = EthereumAddress(formattedRouter),
                  let fromEthAddress = EthereumAddress(fromAddress.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                throw NSError(domain: "Address", code: 0, userInfo: [NSLocalizedDescriptionKey: "Address conversion failed"])
            }

            guard let valueWei = Web3.Utils.parseToBigUInt(amount, units: .eth) else {
                throw NSError(domain: "Conversion", code: 0, userInfo: [NSLocalizedDescriptionKey: "BNB amount conversion failed"])
            }

            let path = endpoint == .swapBnbToIgsc ? [wbnbAddress, igscAddress] : [igscAddress, wbnbAddress]
            let parameters: [AnyObject] = [valueWei, path] as [AnyObject]
            let nonceBigUInt = try web3.eth.getTransactionCount(address: fromEthAddress, onBlock: "pending")
            let latestNonce = try web3.eth.getTransactionCount(address: fromEthAddress, onBlock: "latest")
            let gasPriceBigUInt = try web3.eth.getGasPrice()

            print("Using on-chain nonce pending : \(nonceBigUInt)")
            print("Using on-chain nonce latest: \(latestNonce)")
            print("Using on-chain gasPrice: \(gasPriceBigUInt)")
        

            let contract = web3.contract(routerABI, at: routerAddress, abiVersion: 2)!
            var options = TransactionOptions.defaultOptions
            options.from = fromEthAddress
            options.gasPrice = .manual(gasPriceBigUInt)
            options.nonce = .manual(nonceBigUInt)
            options.gasLimit = .automatic

            guard let tx = contract.read("getAmountsOut", parameters: parameters, extraData: Data(), transactionOptions: options) else {
                throw NSError(domain: "Transaction", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to create getAmountsOut call"])
            }

            let response = try tx.call()
            guard let amountOuts = response["0"] as? [BigUInt], let minOut = amountOuts.last else {
                throw NSError(domain: "Swap", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid amountsOut response"])
            }

            let minimumOut = minOut * 97 / 100
            let deadline = BigUInt(Date().timeIntervalSince1970 + 600)

            let txParameters: [AnyObject] = [
                minimumOut as AnyObject,
                path as AnyObject,
                fromEthAddress as AnyObject,
                deadline as AnyObject
            ]

            guard let txSign = contract.write("swapExactETHForTokens",
                                              parameters: txParameters,
                                              extraData: Data(),
                                              transactionOptions: options) else {
                throw NSError(domain: "Swap", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to build write transaction"])
            }
            var transaction = txSign.transaction
            transaction.value = valueWei
            transaction.gasPrice = gasPriceBigUInt
            transaction.nonce = nonceBigUInt
            transaction.gasLimit = BigUInt(300000)

            try Web3Signer.signTX(transaction: &transaction,
                                  keystore: keystore,
                                  account: fromEthAddress,
                                  password: password)

            guard let encodedTx = transaction.encode() else {
                throw NSError(domain: "Signing", code: -3, userInfo: [NSLocalizedDescriptionKey: "Transaction encoding failed"])
            }

            let signedTxHex = encodedTx.toHexString()
            let hexString = "0x" + signedTxHex
            // Send signed tx to backend
            sendSwapSignedTx(signedTxHex: hexString,
                             totpCode: totpCode,
                             toAddress: fromEthAddress.address,
                             endpoint: endpoint,
                             amount: amount) { result in
                switch result {
                case .success(let response):
                    completion(.success(response.status ?? ""))
                case .failure(let error):
                    completion(.failure(error))
                }
            }

        } catch {
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
            print(" Error during swap logic:", error.localizedDescription)
            completion(.failure(error))
        }
    }

    
    func sendSwapSignedTx(signedTxHex: String, totpCode: String,toAddress: String, endpoint: walletAPIEndPoint,amount:String, completion: @escaping ((Result<SwapCoinModel, Error>) -> ())) {
        var params : parameter = ["signed_tx_hex": signedTxHex,"totp_code": totpCode,"user_id": Store.userDetails?.id?.description ?? "","to_address": toAddress]
        
        if endpoint == .swapBnbToIgsc {
            params["bnb_amount"] = amount
        }
        
        if endpoint == .swapIgscToBnb {
            params["igsc_amount"] = amount
        }
        
        WalletServices.service(endpoint, queryParams: params, service: .post, showHud: false, sendAsRawBody: true) { [weak self] (data, httpCode) in
            guard let _ = self else { return }
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(SwapCoinModel.self, from: data)
                    completion(.success(model))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        if stringData.uppercased().contains("insufficient".uppercased()){
                            CommonUtilities.shared.showAlert(message: "Not enough coins, Please buy more coins to continue the process")
                        } else {
                            CommonUtilities.shared.showAlert(message: stringData)
                        }
                        
                    }
                    let error = NSError(domain: "Backend", code: httpCode,userInfo: [NSLocalizedDescriptionKey: "No data received"])
                    completion(.failure(error))
                }
            } catch let err {
                completion(.failure(err))
                print("WalletServices.checkout error---",err.localizedDescription)
            }
        }
    }
    
    
}


let routerABI = """
[
  {
    "name": "getAmountsOut",
    "type": "function",
    "inputs": [
      { "name": "amountIn", "type": "uint256" },
      { "name": "path", "type": "address[]" }
    ],
    "outputs": [
      { "name": "", "type": "uint256[]" }
    ],
    "stateMutability": "view",
    "payable": false
  },
  {
    "name": "swapExactETHForTokens",
    "type": "function",
    "inputs": [
      { "name": "amountOutMin", "type": "uint256" },
      { "name": "path", "type": "address[]" },
      { "name": "to", "type": "address" },
      { "name": "deadline", "type": "uint256" }
    ],
    "outputs": [
      { "name": "", "type": "uint256[]" }
    ],
    "stateMutability": "payable",
    "payable": true
  }
]
"""

enum AppConstant: String {
    case WBNB_ADDRESS = "0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c"
    case IGSC_CONTRACT_ADDRESS = "0x99232FBbB28f4F91672E1EBb1e3B99f38c6E194c"
    case PANCAKE_ROUTER_ADDRESS = "0x10ED43C718714eb63d5aA57B78B54704E256024E"
}
