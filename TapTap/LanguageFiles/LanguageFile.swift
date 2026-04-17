import Foundation

let APPLE_LANGUAGE_KEY = "AppleLanguages"

class LanguageManager {
    
    static func currentAppleLanguage() -> String {
        let userDefaults = UserDefaults.standard
        if let langArray = userDefaults.object(forKey: APPLE_LANGUAGE_KEY) as? [String],
           let current = langArray.first {
            return current
        }
        return ""
    }
    
    static func currentAppleLanguageFull() -> String {
        let userDefaults = UserDefaults.standard
        if let langArray = userDefaults.object(forKey: APPLE_LANGUAGE_KEY) as? [String],
           let current = langArray.first {
            return current
        }
        return ""
    }
    
    static func setAppleLanguage(to language: String) {
        let userDefaults = UserDefaults.standard
        userDefaults.set([language], forKey: APPLE_LANGUAGE_KEY)
        userDefaults.synchronize()
    }
    
    
}






