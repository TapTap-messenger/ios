import UIKit
import Foundation
import AWSTranslate


class TranslationService {
    
   static let shared = TranslationService()
       private init() {}
       
       func translateText( textToTranslate: String, completion: @escaping (String?, Error?) -> Void) {
           let translateReq = AWSTranslateTranslateTextRequest()
           
           guard let translateRequest = translateReq else {
               completion(nil, NSError(domain: "TranslationService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid request"]))
               return
           }
           
           translateRequest.sourceLanguageCode = "auto"
           translateRequest.targetLanguageCode = LanguageManager.currentAppleLanguage()
           translateRequest.text = textToTranslate
           let translateClient = AWSTranslate.default()
           
           translateClient.translateText(translateRequest) { (response, error) in
               if let error = error {
                   completion(nil, error)
               } else if let translatedText = response?.translatedText {
                   completion(translatedText, nil)
               } else {
                   completion(nil, nil)
               }
           }
       }
    
    func translateTextToEnglish( textToTranslate: String, completion: @escaping (String?, Error?) -> Void) {
        let translateRequest = AWSTranslateTranslateTextRequest()
        translateRequest?.sourceLanguageCode = LanguageManager.currentAppleLanguage()
        translateRequest?.targetLanguageCode = "en"
        translateRequest?.text = textToTranslate
        
        let translateClient = AWSTranslate.default()
        
        translateClient.translateText(translateRequest!) { (response, error) in
            if let error = error {
                completion(nil, error)
            } else if let translatedText = response?.translatedText {
                completion(translatedText, nil)
            } else {
                completion(nil, nil)
            }
        }
        
    }
    
    
    func translateTextForChat( textToTranslate: String, completion: @escaping (String?, Error?) -> Void) {
        let translateRequest = AWSTranslateTranslateTextRequest()
        translateRequest?.sourceLanguageCode = "auto"
        translateRequest?.targetLanguageCode = LanguageManager.currentAppleLanguage()
        translateRequest?.text = textToTranslate
        
        let translateClient = AWSTranslate.default()
        
        translateClient.translateText(translateRequest!) { (response, error) in
            if let error = error {
                completion(nil, error)
            } else if let translatedText = response?.translatedText {
                completion(translatedText, nil)
            } else {
                completion(nil, nil)
            }
        }
    }
    
}
