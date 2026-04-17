import Foundation
import UIKit
import MBProgressHUD

// This structure handles sending API requests.
struct WalletServices {
    static let boundary = "----WebKitFormBoundary7MA4YWxkTrZu0gW"
    
    static func service(apiUrl: String = cryptoAPIUrl, _ api: walletAPIEndPoint, queryParams: Any? = nil, service: Services = .post, showHud: Bool = true, showErr: Bool = true, sendAsRawBody: Bool = false, response: @escaping (Data, Int) -> Void) {
        
        if Reachability.isConnectedToNetwork() {
            
            // If token missing on first launch, fetch it first
            if api != .getAuthToken, (Store.cryptoAuthKey ?? "").isEmpty {
                
                print("cryptoAuthKey empty → fetching new token")
                
                TokenManager.shared.refreshToken { success in
                    
                    if success {
                        print("Token fetched → retrying request")
                        
                        WalletServices.service(apiUrl: apiUrl, api, queryParams: queryParams, service: service, showHud: showHud, showErr: showErr, sendAsRawBody: sendAsRawBody,
                            response: response)
                        
                    } else {
                        print("Token fetch failed")
                        response(Data(), 403)
                    }
                }
                
                return
            }
            
            if showHud {
                DispatchQueue.main.async {
                    if let vc = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
                        MBProgressHUD.showAdded(to: vc, animated: true)
                    }
                }
            }
            
            var fullUrlString = apiUrl + api.rawValue
            
            var requestBody: Data?
            
            if let parameters = queryParams as? [String: Any] {
                if sendAsRawBody == true {
                    requestBody = try? JSONSerialization.data(withJSONObject: parameters, options: [])
                } else {
                    let queryString = self.getString(from: parameters)
                    fullUrlString += queryString
                }
            }
            
            guard let encodedString = fullUrlString.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed),
                  let url = URL(string: encodedString) else {
                return
            }
            
            var request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 300)
            
            request.httpMethod = service.rawValue

            if let body = requestBody {
                request.httpBody = body
            }
            
            // Adding Content-Type and Accept headers
            request.addValue("application/json", forHTTPHeaderField: "Accept")
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            
            if api == .getAuthToken {
                if let authKey = Store.authKey, authKey != "" {
                    request.addValue("Bearer " + (authKey), forHTTPHeaderField: "authorization")
                }
            } else {
                request.setValue("Bearer \(Store.cryptoAuthKey ?? "")", forHTTPHeaderField: "authorization")
            }
            
            print("WalletServices API URL-----", fullUrlString)
            print("WalletServices API Header-----", request.allHTTPHeaderFields as Any)
            print("WalletServices API Params-----", queryParams as Any)
            
            // Making the API request
            let sessionConfiguration = URLSessionConfiguration.default
            let session = URLSession(configuration: sessionConfiguration,delegate: WebServiceDelegate(), delegateQueue: nil)
            session.dataTask(with: request) { (data, jsonResponse, error) in
                
                if let data = data {
                    print("WalletServices--", api.rawValue, String(data: data, encoding: .utf8) ?? "")
                }
                
                if showHud {
                    DispatchQueue.main.async {
                        if let vc = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
                            MBProgressHUD.hide(for: vc, animated: true)
                        }
                    }
                }
                
                if let error = error {
                    print("WalletServices API error-----", error)
                    WalletServices.showAlert(error.localizedDescription, showErr: showErr)
                    response(Data(),400)
                    return
                }
                
                if let httpResponse = jsonResponse as? HTTPURLResponse {
                    print("WalletServices API statusCode-----", httpResponse.statusCode)
                    if (httpResponse.statusCode == 403 && api != .getAuthToken) {
                        
                        print("Token expired → refreshing...")
                        
                        TokenManager.shared.refreshToken { success in
                            
                            if success {
                                print("Token refreshed → retrying request")
                                WalletServices.service(apiUrl: apiUrl, api, queryParams: queryParams, service: service, showHud: showHud, showErr: showErr, sendAsRawBody: sendAsRawBody, response: response)
                                
                            } else {
                                print("Token refresh failed")
                                response(Data(),403)
                            }
                        }
                        
                        return
                    }
                    
                    if let jsonData = data {
                        response(jsonData,httpResponse.statusCode)
                    } else {
                        response(Data(),400)
                    }
                    
                } else {
                    // If response is not an HTTP response, show an error
                    DispatchQueue.main.async {
                        WalletServices.showAlert("Unexpected response type received.", showErr: showErr)
                    }
                }
            }.resume()
        } else {
            self.showAlert(NSLocalizedString(noInternetConnection, comment: ""), showErr: showErr)
        }
    }
    
    
    private static func getString(from dict: Dictionary<String, Any>) -> String {
        var stringDict = String()
        stringDict.append("?")
        for (key, value) in dict {
            let param = key + "=" + "\(value)"
            stringDict.append(param)
            stringDict.append("&")
        }
        stringDict.removeLast() // Remove the last '&'
        return stringDict
    }
    
    private static func showAlert(_ message: String, showErr: Bool) {
        DispatchQueue.main.async {
            if showErr {
                CommonUtilities.shared.showAlert(message: message)
            }
        }
    }
    
}

class WebServiceDelegate: NSObject, URLSessionTaskDelegate {

    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        let progress = Float(totalBytesSent) / Float(totalBytesExpectedToSend)
        DispatchQueue.main.async {
            print("Progress is-----",String(format: "%.0f%%", progress * 100))
        }
    }
}

enum walletAPIEndPoint: String {
    case noEndPoint = ""
    case register = "register"
    case getBalance = "get-balance"
    case enable2fa = "enable-2fa"
    case checkout = "transak/checkout" 
    case swapBnbToIgsc = "swap-bnb-to-igsc"
    case swapIgscToBnb = "swap-igsc-to-bnb"
    case getUSDTBalance = "get-balance-usdt"
    case getIGSCBalance = "get-balance-igscoin"
    case getBNBBalance = "get-balance-bnb"
    case getXRPBalance = "get-balance-xrp"
    case getSOLBalance = "get-balance-sol"
    case getETHBalance = "get-balance-eth"
    case getWalletAddresses = "get-wallet-addresses"
    case getBNBHistory = "get-bnb-history"
    case getUSDTHistory = "get-usdt-history"
    case getXRPHistory = "get-xrp-history"
    case getIGSCHistory = "get-igsc-history"
    case getSolHistory = "get-sol-history"
    case getEthHistory = "get-eth-history"
    case sendBNB = "send-bnb"
    case sendXRP = "send-xrp"
    case sendUSDT = "send-usdt"
    case sendIGSC = "send-igscoin"
    case sendSol = "send-sol"
    case sendEth = "send-eth"
    case nonce = "nonce"
    case gasPrice = "gas-price"
    case getXRPFee = "get-xrp-fee"
    case getXRPLedgerIndex = "get-xrp-ledger-index"
    case getXRPSequence = "get-xrp-sequence"
    case getSolanaBlockhash = "get-solana-blockhash"
    case exchangeEnabled = "apple/mobile/config"
    case getAuthToken = "auth/exchange"
    case getUserWalletAddress = "get-user-wallet-address"
}


class TokenManager {
    
    static let shared = TokenManager()
    
    private init() {}
    
    private var isRefreshing = false
    private var retryQueue: [() -> Void] = []
    
    
    func refreshToken(completion: @escaping (Bool) -> Void) {
        
        if isRefreshing {
            retryQueue.append { completion(true) }
            return
        }
        
        isRefreshing = true
        
        WalletServices.service(.getAuthToken, service: .post, showHud: false, showErr: false) { data, httpCode in
            
            self.isRefreshing = false
            
            if httpCode == 200 {
                
                do {
                    let model = try JSONDecoder().decode(TokenAuthModel.self, from: data)
                    
                    Store.cryptoAuthKey = model.accessToken ?? ""
                    
                    completion(true)
                    
                    self.retryQueue.forEach { $0() }
                    self.retryQueue.removeAll()
                    
                } catch {
                    
                    completion(false)
                }
                
            }
            else if httpCode == 403 {
                DispatchQueue.main.async {
                    self.navigateToMainScreen()
                    CommonUtilities.shared.showAlert(message: "Oops! Something went wrong")
                    completion(false)
                }
            }
            else {
                completion(false)
            }
        }
    }
    
     func navigateToMainScreen() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let tabBarController = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as? TabBarVC else { return }
         tabBarController.selectedIndex = 0
        let nav = UINavigationController(rootViewController: tabBarController)
        nav.isNavigationBarHidden = true
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = nav
            window.makeKeyAndVisible()
        }
    }
    
}
