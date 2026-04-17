//
//  Store.swift
//  Fiterit
//
//  Created by Apple on 18/08/18.
//  Copyright © 2018 Gurindercql. All rights reserved.
//

import Foundation

class Store {
    
    class var authKey: String? {
        set {
            Store.saveValue(newValue, .authKey)
        } get {
            return Store.getValue(.authKey) as? String
        }
    }
    
    class var cryptoAuthKey: String? {
        set {
            Store.saveValue(newValue, .cryptoHeaderToken)
        }
        get {
            let token = Store.getValue(.cryptoHeaderToken) as? String
            
            if let token = token, !token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return token
            }
            
            // default value if nil or empty
            return "" //cryptoHeaderKey
        }
    }
    
    
    class var deviceToken: String? {
        set {
            Store.saveValue(newValue, .deviceToken)
        } get {
            return Store.getValue(.deviceToken) as? String
        }
    }
    
    
    class var pushKitToken: String? {
        set {
            Store.saveValue(newValue, .voip)
        } get {
            return Store.getValue(.voip) as? String
        }
    }
    
    
    
    class var userTOTP: String? {
        set {
            Store.saveValue(newValue, .userTOTP)
        } get {
            return Store.getValue(.userTOTP) as? String
        }
    }
    
    class var autoLogin: Bool {
        set {
            Store.saveValue(newValue, .autoLogin)
        } get {
            return Store.getValue(.autoLogin) as? Bool ?? false
        }
    }
    
    class var userDetails: AuthModelBody? {
        set {
            Store.saveUserDetails(newValue, .userDetails)
        } get {
            return Store.getUserDetails(.userDetails)
        }
    }
    
    class var appSettings: AppSettingModel? {
        set {
            Store.saveUserDetails(newValue, .settings)
        } get {
            return Store.getUserDetails(.settings)
        }
    }
    
    class var cryptoData: [TokenListModel]? {
        set {
            Store.saveUserDetails(newValue, .cryptoData)
        } get {
            return Store.getUserDetails(.cryptoData)
        }
    }
    
    class var cryptoInUSD: String? {
        set {
            Store.saveValue(newValue, .cryptoInUSD)
        } get {
            return Store.getValue(.cryptoInUSD) as? String
        }
    }
    
    
    class var defaultEmoji: [String]? {
        set {
            Store.saveValue(newValue, .defaultEmoji)
        } get {
            return Store.getValue(.defaultEmoji) as? [String]
        }
    }
    
    static var remove: DefaultKeys! {
        didSet {
            Store.removeKey(remove)
        }
    }
    
    //MARK:-  Private Functions
    private class func removeKey(_ key: DefaultKeys){
        UserDefaults.standard.removeObject(forKey: key.rawValue)
        if key == .userDetails{
            UserDefaults.standard.removeObject(forKey: DefaultKeys.authKey.rawValue)
        }
        UserDefaults.standard.synchronize()
    }
    private class func saveValue(_ value: Any? ,_ key:DefaultKeys){
        var data: Data?
        if let value = value{
            data = NSKeyedArchiver.archivedData(withRootObject: value)
        }
        UserDefaults.standard.set(data, forKey: key.rawValue)
        UserDefaults.standard.synchronize()
    }
    private class func saveUserDetails<T: Codable>(_ value: T?, _ key: DefaultKeys){
        var data: Data?
        if let value = value{
            data = try? PropertyListEncoder().encode(value)
        }
        Store.saveValue(data, key)
    }
    private class func getUserDetails<T: Codable>(_ key: DefaultKeys) -> T?{
        if let data = self.getValue(key) as? Data{
            let loginModel = try? PropertyListDecoder().decode(T.self, from: data)
            return loginModel
        }
        return nil
    }
    private class func getValue(_ key: DefaultKeys) -> Any
    {
        if let data = UserDefaults.standard.value(forKey: key.rawValue) as? Data
        {
            if let value = NSKeyedUnarchiver.unarchiveObject(with: data)
            {
                return value
            }
            else
            {
                return ""
            }
        }
        else
        {
            return ""
        }
    }
}

