//
//  APIRequest.swift
//
//  Created by apple on 11/09/19.
//  Copyright © 2019 apple. All rights reserved.
//

import Foundation
import UIKit
import MBProgressHUD

struct WebService {
    
    static let boundary = "----WebKitFormBoundary7MA4YWxkTrZu0gW"
    
    static func service<Model: Codable>(_ api: APIs, urlAppendId: Any? = nil,form_urlencoded : Bool = false, param: Any? = nil, service: Services = .post ,showHud: Bool = true,showErr : Bool = true, response:@escaping (Model,Data,Any) -> Void)  {
        if Reachability.isConnectedToNetwork() {
            
            if showHud  {
                DispatchQueue.main.async {
                    if let vc = UIApplication.shared.keyWindow {
                        MBProgressHUD.showAdded(to:vc, animated: true)
                    }
                }
            }
            
            var fullUrlString = baseURL + api.rawValue
            
            if let idApend = urlAppendId {
                fullUrlString = baseURL + api.rawValue + "\(idApend)"
            }
            
            if service == .get {
                if let parm = param {
                    if parm is String {
                        fullUrlString.append("?")
                        fullUrlString += (parm as! String)
                    } else if parm is Dictionary<String, Any> {
                        fullUrlString += self.getString(from: parm as! Dictionary<String, Any>)
                    } else {
                        assertionFailure("Parameter must be Dictionary or String.")
                    }
                }
            }
#if DEBUG
            print("API URL-----",fullUrlString)
            print("API PARAMS-----",param as Any)
            print("API METHOD-----",service.rawValue as Any)
#endif
            guard let encodedString = fullUrlString.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) else { return }
            var request = URLRequest(url: URL(string: encodedString)!, cachePolicy: URLRequest.CachePolicy.useProtocolCachePolicy, timeoutInterval: 2500)
            
            request.httpMethod = service.rawValue
            
            if let authKey = Store.authKey, authKey != ""  {
                request.addValue("Bearer " + authKey, forHTTPHeaderField: "authorization")
                #if DEBUG
                print("authKey---\("Bearer " + authKey)")
                #endif
            }
            
            request.addValue("application/json", forHTTPHeaderField: "Accept")
            request.addValue(securitykey, forHTTPHeaderField: "securitykey")
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            
            if service == .delete {
                
                request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                if let param = param {
                    if param is String {
                        let postData = NSMutableData(data: (param as! String).data(using: String.Encoding.utf8)!)
                        request.httpBody = postData as Data
                    } else if param is Dictionary<String, Any> {
                        var parm = self.getString(from: param as! Dictionary<String, Any>)
                        parm.removeFirst()
                        let postData = NSMutableData(data: parm.data(using: String.Encoding.utf8)!)
                        request.httpBody = postData as Data
                    }
                }
            }
            
            if service == .put || service == .post {
                if form_urlencoded == true {
                    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                    if let param = param {
                        if param is String {
                            let postData = NSMutableData(data: (param as! String).data(using: String.Encoding.utf8)!)
                            request.httpBody = postData as Data
                        } else if param is Dictionary<String, Any> {
                            var parm = self.getString(from: param as! Dictionary<String, Any>)
                            
                            parm.removeFirst()
                            let postData = NSMutableData(data: parm.data(using: String.Encoding.utf8)!)
                            request.httpBody = postData as Data
                        }
                    }
                } else {
                    if let parameter = param {
                        if parameter is String {
                            request.httpBody = (parameter as! String).data(using: .utf8)
                        } else if parameter is Dictionary<String, Any> {
                            var body = Data()
                            for (key, Value) in parameter as! Dictionary<String, Any> {
                                if let imageInfo = Value as? ImageStructInfo{
                                    body.append("--\(boundary)\r\n")
                                    body.append("Content-Disposition: form-data; name=\"\(imageInfo.key)\"; filename=\"\(imageInfo.fileName)\"\r\n")
                                    body.append("Content-Type: \(imageInfo.type)\r\n\r\n")
                                    body.append(imageInfo.data)
                                    body.append("\r\n")
                                    request.httpBody = body
                                    
                                } else if let images = Value as? [ImageStructInfo] {
                                    for value in images {
                                        body.append("--\(boundary)\r\n")
                                        body.append("Content-Disposition: form-data; name=\"\(value.key)\"; filename=\"\(value.fileName)\"\r\n")
                                        body.append("Content-Type: \(value.type)\r\n\r\n")
                                        body.append(value.data)
                                        body.append("\r\n")
                                        request.httpBody = body
                                    }
                                    
                                } else {
                                    body.append("--\(boundary)\r\n")
                                    body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
                                    body.append("\(Value)\r\n")
                                }
                            }
                            body.append("--\(boundary)--\r\n")
                            request.httpBody = body
                        } else {
                            assertionFailure("Parameter must be Dictionary or String.")
                        }
                    }
                }
            }
            
            let sessionConfiguration = URLSessionConfiguration.default
            let session = URLSession(configuration: sessionConfiguration,delegate: WebServiceDelegate(),delegateQueue: nil)
            
            session.dataTask(with: request) { (data, jsonResponse, error) in
                
                if showHud {
                    DispatchQueue.main.async {
                        if let vc = UIApplication.shared.keyWindow{
                            MBProgressHUD.hide(for: vc, animated: true)
                        }
                    }
                }
                
                if let httpResponse = jsonResponse as? HTTPURLResponse, let newToken = httpResponse.value(forHTTPHeaderField: "X-New-Access-Token"), !newToken.isEmpty {
                    Store.authKey = newToken
                    print("New Access Token:", newToken)
                }
                
                if error != nil {
                    WebService.showAlert(error!.localizedDescription, showErr: showErr)
                } else {
                    if let jsonData = data {
                      // print("WebServices---",(api.rawValue), String(data: jsonData, encoding: .utf8) ?? "")
                        do {
                            let jsonSer = try JSONSerialization.jsonObject(with: jsonData, options: .mutableContainers) as! [String: Any]
                            let codeInt = jsonSer["code"] as? Int ?? 0
                            let code = "\(codeInt)"
                            
                            if code == "403" {
                                
                                Store.autoLogin = false
                                Store.userDetails = nil
                                Store.cryptoData = nil
                                Store.authKey = nil
                                Store.cryptoAuthKey = nil
                                RTMServices.shared.logoutRTM()
                                SocketIOManager.sharedInstance.socket.disconnect()
                                DispatchQueue.main.async {
                                    
                                    let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                                    let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
                                    let nav = UINavigationController(rootViewController: redViewController)
                                    nav.isNavigationBarHidden = true
                                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                       let window = windowScene.windows.first {
                                        window.rootViewController = nav
                                        window.makeKeyAndVisible()
                                    }
                                    WebService.showAlert(NSLocalizedString("Session expired", comment: ""), showErr: true)
                                }
                                
                                
                                
                            } else if code != "200" {
                                DispatchQueue.main.async {
                                    if let errorMessage = jsonSer["msg"] as? String {
                                        if errorMessage == "Unauthenticated." {
                                            Store.userDetails = nil
                                            Store.autoLogin = false
                                            Store.cryptoData = nil
                                        }  else   {
                                            if errorMessage != "Data not found"
                                            {
                                                WebService.showAlert(errorMessage, showErr: showErr)
                                            }
                                        }
                                    } else if let message = jsonSer["message"] as? String {
                                        
                                        if message == "Unauthenticated."  {
                                            Store.userDetails = nil
                                            Store.autoLogin = false
                                            Store.cryptoData = nil
                                        } else {
                                            if message != "Data not found" {
                                                WebService.showAlert(message,showErr: showErr)
                                            }
                                        }
                                    }
                                }
                            } else {
                                let decoder = JSONDecoder()
                                let model = try decoder.decode(Model.self, from: jsonData)
                                DispatchQueue.main.async {
                                    response(model,jsonData,jsonSer)
                                }
                            }
                        } catch let err {
                            print(err)
                            WebService.showAlert(err.localizedDescription, showErr: showErr)
                        }
                    }
                }
            }.resume()
        } else {
            self.showAlert(NSLocalizedString(noInternetConnection, comment: ""),showErr: showErr)
        }
    }
    
    private static func showAlert(_ message: String, showErr : Bool) {
        DispatchQueue.main.async {
            if showErr {
                TranslationService.shared.translateText(textToTranslate: message) { translatedText, error in
                    if let translatedText = translatedText {
                        CommonUtilities.shared.showAlert(message: translatedText)
                    } else {
                        CommonUtilities.shared.showAlert(message: message)
                    }
                }
            }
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
        stringDict.removeLast()
        return stringDict
    }
}

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8){
            append(data)
        }
    }
}

extension UIImage {
    
    func toData() -> Data {
        let fixedImage = self.fixedOrientation()
        return fixedImage.jpegData(compressionQuality: 0.6)!
    }
    
    func isEqualToImage(image: UIImage) -> Bool {
        let data1: Data = self.pngData()!
        let data2: Data = image.pngData()!
        return data1 == data2
    }
}

struct ImageStructInfo {
    var fileName: String
    var type: String
    var data: Data
    var key: String
}
