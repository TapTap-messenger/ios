//
//  SendCoinViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 26/06/25.
//

import Foundation
import WalletCore
import CryptoKit
import Security
import CommonCrypto
import web3swift
import BigInt
import CryptoSwift
import SolanaSwift

final class SendCoinViewModel {
    
    let pancakeRouterAddress = EthereumAddress("0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c")!
    // PancakeSwap V2 Router
    let WBNBAddress = EthereumAddress("0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c")  // WBNB Token
    let IGSCAddress = EthereumAddress("0x99232FBbB28f4F91672E1EBb1e3B99f38c6E194c")
    
    
    //MARK: Send coin to user
    func sendCoinToUser(coinType: coinTypeEnum,toAddress: String,totpCode: String,amount: String,signedTx: String,onSuccess: @escaping((Result<SendCoinModel,Error>)->())) {
        
        if signedTx.isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Failed to generate sign transaction", comment: ""))
            return
        }
        
        let endPoint = coinType == .IGSC ? walletAPIEndPoint.sendIGSC : coinType == .BNB ? walletAPIEndPoint.sendBNB : coinType == .USDT ? walletAPIEndPoint.sendUSDT : coinType == .XRP ? walletAPIEndPoint.sendXRP : coinType == .SOLANA ? walletAPIEndPoint.sendSol : walletAPIEndPoint.sendEth
        
        var params : parameter = ["user_id": (Store.userDetails?.id ?? 0).description,"to_address": toAddress,"amount": amount,"totp_code": totpCode]
        
        if coinType == .SOLANA {
            params["signed_transaction_base64"] = signedTx
        } else {
            params["signed_tx_hex"] = signedTx
        }
        
        WalletServices.service(endPoint,queryParams: params,service: .post,sendAsRawBody: true) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(SendCoinModel.self, from: data)
                    onSuccess(.success(model))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        if stringData.lowercased().contains("gas".lowercased()) || stringData.lowercased().contains("insufficient".lowercased()) {
                            CommonUtilities.shared.showAlert(message: "Not enough coin, Please buy more coins to continue the process")
                        } else {
                            CommonUtilities.shared.showAlert(message: stringData)
                        }
                    }
                    
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch let err {
                onSuccess(.failure(err))
                print("WalletServices.sendCoinToUser error---",err.localizedDescription)
            }
        }
    }
    
    
    
    
    func signBNBETHTransaction(coinType:coinTypeEnum,wallet: HDWallet, toAddress: String, amount: Double,onSuccess: @escaping((Result<String,Error>)->())) {
        do {
            let privateKey = wallet.getKeyForCoin(coin: .ethereum)
            let pkData = privateKey.data
            let password = ""
            guard let keystore = try EthereumKeystoreV3(privateKey: pkData,password: password) else {
                onSuccess(.failure(CryptoError.emptyResponse))
                return
            }
            
            let fromAddress = keystore.addresses?.first?.address ?? ""
            
            self.fetchNonce(address: fromAddress) { [weak self] result in
                guard let self = self else { return }
                switch result {
                    
                case .success(let nonce):
                    
                    self.fetchGasPrice { [weak self] result in
                        guard let _ = self else { return }
                        switch result {
                        case .success(let gasPrice):
                            
                            do {
                                let valueWei = (amount * pow(10, 18))
                                
                                guard let nonce = BigUInt(nonce) else {
                                    onSuccess(.failure(CryptoError.unknownError))
                                    return
                                }
                                guard let gasPrice = BigUInt(gasPrice) else {
                                    onSuccess(.failure(CryptoError.unknownError))
                                    return
                                }
                                
                               
                                
//                                                let eip155V = BigUInt(56 * 2 + 35)
                                var transaction = EthereumTransaction(
                                    nonce: nonce,
                                    gasPrice: gasPrice,
                                    gasLimit: 21000,
                                    to: EthereumAddress(toAddress)!,
                                    value: BigUInt(valueWei),
                                    data: Data(),
                                    v: 0,
                                    r: 0,
                                    s: 0,
                                    
                                )
                                let chainId = coinType == .BNB ? 56 : 1
                                transaction.UNSAFE_setChainID(BigUInt(chainId))
                                
                                try Web3Signer.signTX(transaction: &transaction, keystore: keystore, account: EthereumAddress(fromAddress)!, password: password)
                                
                                guard let rlpData = transaction.encode(chainID: BigUInt(chainId)) else {
                                    throw CryptoError.parsingError
                                }
                                
                                let final = "0x" + rlpData.toHexStringNew()
                                onSuccess(.success(final))
                            } catch {
                                onSuccess(.failure(error))
                            }
                        case .failure(let error):
                            print(error.localizedDescription)
                            onSuccess(.failure(error))
                        }
                    }
                    
                case .failure(let error):
                    print(error.localizedDescription)
                    onSuccess(.failure(error))
                }
            }
            
        } catch {
            print(error.localizedDescription)
            onSuccess(.failure(error))
        }
    }

  
    func signERC20Transaction(
        coin: coinTypeEnum,
        wallet: HDWallet,
        toAddress: String,
        amount: Double,onSuccess: @escaping ((Result<String,Error>)->()))  {
           
            
            let privateKey = wallet.getKeyForCoin(coin: .ethereum)
            let pkData = privateKey.data
            let password = "" // memory keystore doesn't need password, can be empty
            
            // 1. Create keystore
            guard let keystore = try? EthereumKeystoreV3(privateKey: pkData, password: password) else {
                onSuccess(.failure(CryptoError.conversionError))
                return
            }
            
            guard let fromAddress = keystore.addresses?.first else {
                onSuccess(.failure(CryptoError.conversionError))
                return
            }
            
            guard let toEthAddress = EthereumAddress(toAddress) else {
                onSuccess(.failure(CryptoError.invalidAddress))
                return
            }
            
            self.fetchNonce(address: fromAddress.address) { [weak self] result in
                guard let self = self else { return }
                switch result {
                    
                case .success(let nonce):
                    self.fetchGasPrice { [weak self] result in
                        guard let self = self else { return }
                        switch result {
                        case .success(let gasPrice):
                            do {
                                
                                let (tokenContract, decimals, chainId): (String, Int, Int) = {
                                    if coin == .IGSC {
                                        return ("0x99232FBbB28f4F91672E1EBb1e3B99f38c6E194c", 13, 56) // BSC
                                    } else {
                                        return ("0xdAC17F958D2ee523a2206206994597C13D831ec7", 6, 1) // Ethereum
                                    }
                                }()
                                
                                
                                let rpcURL = URL(string: "https://bsc-dataseed.binance.org/")!
                                let web3 = coin == .IGSC ? try Web3.new(rpcURL) : Web3.InfuraMainnetWeb3()
                                web3.addKeystoreManager(KeystoreManager([keystore]))
                                web3.provider.network = Networks.Custom(networkID: BigUInt(chainId))
                                let scaledAmount = try self.convertAmountToBigUInt(amount, decimals: decimals)
                                guard let tokenAddress = EthereumAddress(tokenContract) else {
                                    throw CryptoError.invalidAddress
                                }
                                
                                guard let gasPrice = BigUInt(gasPrice) else {
                                    onSuccess(.failure(CryptoError.unknownError))
                                    return
                                }
                                
                                guard let nonce = BigUInt(nonce) else {
                                    onSuccess(.failure(CryptoError.unknownError))
                                    return
                                }
                                
                                guard let contract = web3.contract(Web3.Utils.erc20ABI, at: tokenAddress, abiVersion: 2) else {
                                    onSuccess(.failure(CryptoError.unknownError))
                                    return
                                }
                                
                                let parameters: [AnyObject] = [toEthAddress, scaledAmount] as [AnyObject]
                                
                                var options = TransactionOptions.defaultOptions
                                options.value = .zero
                                options.from = fromAddress
                                options.to = tokenAddress
                                options.gasPrice = .manual(gasPrice)
                                options.gasLimit = .automatic
                                options.nonce = .manual(nonce)
                                
                                guard let tx = contract.write("transfer", parameters: parameters, extraData: Data(), transactionOptions: options) else {
                                    throw CryptoError.transactionCreationFailed
                                }
                            
                                
                                let gasLimit = try tx.estimateGasPromise().wait()
                                
                                var transaction = tx.transaction
                                transaction.to = tokenAddress
                                transaction.value = BigUInt(0)
                                transaction.gasPrice = gasPrice
                                transaction.gasLimit = gasLimit
                                transaction.nonce = nonce
                                
                                
                                // 7. Sign transaction
                                try Web3Signer.signTX(transaction: &transaction, keystore: keystore, account: fromAddress, password: password)
                                
                                // 8. RLP encode and return signed tx
                                guard let rlpEncoded = transaction.encode(chainID: BigUInt(chainId)) else {
                                    throw CryptoError.encodingFailed
                                }
                                
                                let final = "0x" + rlpEncoded.toHexStringNew()
                                onSuccess(.success(final))
                            } catch {
                                onSuccess(.failure(error))
                            }
                            
                        case .failure(let error):
                            onSuccess(.failure(error))
                        }
                    }
                case .failure(let error):
                    onSuccess(.failure(error))
                }
            }
        }
    
    
    func signSOLTransaction(wallet: HDWallet,toAddress: String,amount: Double, completion: @escaping (Result<String, Error>) -> Void) {
        let privateKey = wallet.getKeyForCoin(coin: .solana)
        let publicKey = privateKey.getPublicKeyEd25519()
        
        self.fetchSolanaBlockhash { [weak self] result in
            guard let _ = self else { return }
            switch result {
                
            case .success(let blockhash):
                do {
                    let lamportsDecimal = Decimal(amount) * Decimal(1_000_000_000)
                    let lamportsUInt64 = NSDecimalNumber(decimal: lamportsDecimal).uint64Value
                    let fromPubkey = try PublicKey(data: publicKey.data)
                    let toPubkey = try PublicKey(string: toAddress)
                    
                    let secretKey64 = privateKey.data + publicKey.data
                    
                    
                    let instruction = SystemProgram.transferInstruction(
                        from: fromPubkey,
                        to: toPubkey,
                        lamports: lamportsUInt64
                    )
                    
                    var transaction = Transaction()
                    transaction.instructions = [instruction]
                    transaction.feePayer = fromPubkey
                    // transaction.add(instruction: instruction)
                    transaction.recentBlockhash = blockhash
                    
                    let KeyPair = try KeyPair(secretKey: secretKey64)
                    try transaction.sign(signers: [KeyPair])
                    let serializedTx = try transaction.serialize().base64EncodedString()
                    completion(.success(serializedTx))
                } catch {
                    print(error.localizedDescription)
                    completion(.failure(error))
                }
                
                
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    
    func signXRPTransaction(
        wallet: HDWallet,
        toAddress: String,
        amount: Double,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        let fromAddress = wallet.getAddressForCoin(coin: .xrp)
        let privateKey = wallet.getKeyForCoin(coin: .xrp)
        
        
        
        fetchXRPSequence(address: fromAddress) { [weak self] seqResult in
            guard let self = self else { return }
            switch seqResult {
            case .success(let sequence):
                self.fetchXRPLedgerIndex {  [weak self] ledgerResult in
                    guard let self = self else { return }
                    switch ledgerResult {
                    case .success(let ledgerIndex):
                        self.fetchXRPFee { feeResult in
                            switch feeResult {
                            case .success(let fee):
                                
                                let dropsDecimal = Decimal(amount) * Decimal(1_000_000)
                                let amountDrops = NSDecimalNumber(decimal: dropsDecimal).uint64Value
                                
                                let lastLedgerSequence = ledgerIndex + 10
                                
                                let input = RippleSigningInput.with {
                                    
                                    $0.fee = Int64(fee)
                                    $0.sequence = UInt32(sequence)
                                    $0.lastLedgerSequence = UInt32(lastLedgerSequence)
                                    $0.privateKey = privateKey.data
                                    $0.account = fromAddress
                                    $0.opPayment = RippleOperationPayment.with {
                                        $0.amount = Int64(amountDrops)
                                        $0.destination = toAddress
                                    }
                                }
                                
                                let output: RippleSigningOutput = AnySigner.sign(input: input, coin: .xrp)
                                
                                let hexTx = output.encoded.toHexStringNew()
                                completion(.success(hexTx))
                                
                            case .failure(let error):
                                completion(.failure(error))
                            }
                        }
                        
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func convertAmountToBigUInt(_ amount: Double, decimals: Int) throws -> BigUInt {
        let nsAmount = NSDecimalNumber(value: amount)
        let multiplier = NSDecimalNumber(decimal: pow(10, decimals))
        let result = nsAmount.multiplying(by: multiplier)
        
        let rounded = result.rounding(accordingToBehavior: NSDecimalNumberHandler(
            roundingMode: .down,
            scale: 0,
            raiseOnExactness: false,
            raiseOnOverflow: false,
            raiseOnUnderflow: false,
            raiseOnDivideByZero: true
        ))
        
        guard let bigUInt = BigUInt(rounded.stringValue) else {
            throw CryptoError.conversionError
        }
        
        return bigUInt
    }
    
    
    func fetchNonce(address: String,onSuccess: @escaping((Result<String,Error>)->())) {
        let params = ["address":address]
        WalletServices.service(.nonce,queryParams: params,service: .get) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do  {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(NonceResponse.self, from: data)
                    onSuccess(.success(model.nonce))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch {
                print("Error catch in fetchXRPSequence",error.localizedDescription)
                onSuccess(.failure(error))
            }
        }
    }
    
    func fetchSolanaBlockhash(onSuccess: @escaping ((Result<String,Error>)->())) {
        
        WalletServices.service(.getSolanaBlockhash,service: .get) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do  {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(BlockhashResponse.self, from: data)
                    onSuccess(.success(model.blockhash))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch {
                print("Error catch in fetchXRPSequence",error.localizedDescription)
                onSuccess(.failure(error))
            }
        }
    }
    
    func fetchXRPSequence(address: String,onSuccess: @escaping ((Result<UInt32,Error>)->())) {
        let params = ["address": address]
        WalletServices.service(.getXRPSequence,queryParams: params,service: .get) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do  {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(XRPSequenceResponse.self, from: data)
                    onSuccess(.success((model.sequence)))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch {
                print("Error catch in fetchXRPSequence",error.localizedDescription)
                onSuccess(.failure(error))
            }
        }
    }
    
    
    func fetchXRPLedgerIndex(onSuccess: @escaping((Result<Int,Error>)->())) {
        
        WalletServices.service(.getXRPLedgerIndex,service: .get) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do  {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(LedgerIndexResponse.self, from: data)
                    onSuccess(.success(Int(model.ledger_index)))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch {
                print("Error catch in fetchXRPLedgerIndex",error.localizedDescription)
                onSuccess(.failure(error))
            }
        }
    }
    
    
    func fetchXRPFee(onSuccess: @escaping((Result<Int,Error>)->())) {
        WalletServices.service(.getXRPFee,service: .get) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do  {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(XRPFeeResponse.self, from: data)
                    onSuccess(.success(Int(model.fee)))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch {
                print("Error catch in fetchXRPFee",error.localizedDescription)
                onSuccess(.failure(error))
            }
        }
    }
    
    
    func fetchGasPrice(onSuccess: @escaping ((Result<String,Error>)->()))  {
        
        WalletServices.service(.gasPrice,service: .get) { [weak self] data, httpCode in
            guard let _ = self else { return }
            do  {
                if httpCode == 200 {
                    let model = try JSONDecoder().decode(GasPriceResponse.self, from: data)
                    onSuccess(.success(model.gas_price))
                } else {
                    if let stringData = String(data: data, encoding: .utf8) {
                        CommonUtilities.shared.showAlert(message: stringData)
                    }
                    let error = NSError(domain: "", code: httpCode)
                    onSuccess(.failure(error))
                }
            } catch {
                print("Error catch in fetchGasPrice",error.localizedDescription)
                onSuccess(.failure(error))
            }
        }
    }
    
    
    
    
    
    private struct NonceResponse: Decodable {
        let nonce: String
    }
    
    private struct GasPriceResponse: Decodable {
        let gas_price: String
    }
    
    private struct BlockhashResponse: Decodable {
        let blockhash: String
    }
    
    private struct XRPSequenceResponse: Decodable {
        let sequence: UInt32
    }
    
    private struct LedgerIndexResponse: Decodable {
        let ledger_index: UInt32
    }
    
    private struct XRPFeeResponse: Decodable {
        let fee: UInt64
    }
    
    
}

enum SendFlowError: Error {
    case conversionError
}

