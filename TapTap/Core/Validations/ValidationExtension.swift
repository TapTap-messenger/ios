//
//  CheckValidations.swift
//  Schedula
//
//  Created by apple on 11/09/19.
//  Copyright © 2019 apple. All rights reserved.
//

import UIKit
class Validation {
    
    public func validateName(name: String) ->Bool {
        // Length be 18 characters max and 3 characters minimum, you can always modify.
        let nameRegex = "_^\\w{3,18}$"
        let trimmedString = name.trimmingCharacters(in: .whitespaces)
        let validateName = NSPredicate(format: "SELF MATCHES %@", nameRegex)
        let isValidateName = validateName.evaluate(with: trimmedString)
        return isValidateName
    }
    
    public func validaPhoneNumber(phoneNumber: String) -> Bool {
        let phoneNumberRegex =  "^[0-8]{8,12}$" //"^[6-9]\\d{9}$"
        let trimmedString = phoneNumber.trimmingCharacters(in: .whitespaces)
        let validatePhone = NSPredicate(format: "SELF MATCHES %@", phoneNumberRegex)
        let isValidPhone = validatePhone.evaluate(with: trimmedString)
        return isValidPhone
    }
    
    public func validateEmailId(emailID: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let trimmedString = emailID.trimmingCharacters(in: .whitespaces)
        let validateEmail = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        let isValidateEmail = validateEmail.evaluate(with: trimmedString)
        return isValidateEmail
    }
    
    public func validatePassword(password: String) -> Bool {
            //Minimum 8 characters at least 1 Alphabet and 1 Number:
            //"^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{8,}$"
            let passRegEx = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[$@$!%*?&#])[A-Za-z\\d$@$!%*?&#]{8,12}"
            let trimmedString = password.trimmingCharacters(in: .whitespaces)
            let validatePassord = NSPredicate(format:"SELF MATCHES %@", passRegEx)
            let isvalidatePass = validatePassord.evaluate(with: trimmedString)
            return isvalidatePass
        }
}



class CheckValidations: NSObject{
    
//     MARK: - SIGNUP -  VALDATION
    class func validateSignUp(image: UIImage, name: String, email: String, password: String,confirmPassword: String, isTermAccepted: Bool ) -> Bool{
        if image.isEqualToImage(image: UIImage(named: "placeHolder")!) == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidImage.rawValue, comment: "") )
            return false
        } else if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidName.rawValue, comment: "") )
            return false
        } else if !name.isAlphanumeric {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidNameError.rawValue, comment: ""))
            return false
        } else if email.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return false
        } else if !Validation().validateEmailId(emailID: email){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return false
        } else if password.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPassword.rawValue, comment: ""))
            return false
        } else if (password.count < 8 || password.count > 15) {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.passwordRangeError.rawValue, comment: ""))
            return false
        } else if confirmPassword.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: RegexMessage.invalidConfPassword.rawValue)
            return false
        } else if password != confirmPassword {
            CommonUtilities.shared.showAlert(message: RegexMessage.invalidConfirmPassword.rawValue)
            return false
        } else if isTermAccepted == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidTerms.rawValue, comment: ""))
            return false
        }

        return true
    }
    
    //MARK: - LOGIN - VALIDATION
    class func validateLogin(email: String, password: String) -> Bool{
        if email.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return false
        } else if !Validation().validateEmailId(emailID: email){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return false
        } else if password.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPassword.rawValue, comment: ""))
            return false
        }
        return true
    }
    class func validReminder(startDate: String , endDate : String )-> Bool{
        if startDate.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.startDate.rawValue, comment: ""))
        }else if  endDate.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.endDate.rawValue, comment: ""))
        }
        return true
    }
    
    //MARK: - FORGOT PASSWORD - VALIDATION
    class func validateForgot(email: String) -> Bool{
        if email.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return false
        }else if !Validation().validateEmailId(emailID: email){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    
    //MARK: - CHANGE PASSWORD - VALIDATION
    class func validateChangePassword(oldPass: String, newPass: String, confirmPass : String)-> Bool{
        if oldPass.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidOldPassword.rawValue, comment: ""))
            return false
        }
//        else if oldPass != oldPass{
//            CommonUtilities.shared.showAlert(message: RegexMessage.oldpass.rawValue)
//        }
        
        else if newPass.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidNewPassword.rawValue, comment: ""))
            return false
        } else if (newPass.count < 8 ){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.passwordRangeError.rawValue, comment: ""))
        }
        else if confirmPass.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidConfPassword.rawValue, comment: ""))
            return false
        }
//        else if !Validation().validatePassword(password: newPass){
//            CommonUtilities.shared.showAlert(message: RegexMessage.strongPasswordError.rawValue)
//            return false
//        }
        else if newPass != confirmPass{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidConfirmPassword.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    // MARK: -  CONTACT US VALIDATION
    class func validateContactUs(name: String, email: String, subject: String, message : String)-> Bool{
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidName.rawValue, comment: ""))
            return false
        }else if email.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return false
        }else if email.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return false
        }
        else if subject.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.enterSubject.rawValue, comment: ""))
            return false
        }
        else if message.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.enterMessage.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    // MARK: EDIT PROFILE - VALIDATION
    class func validateProfile( profile : UIImageView, name: String, Phone : String, email : String, country : String,gender: String) -> Bool{
        
        if ((profile.image?.isEqualToImage(image: UIImage(named: "Group 16221")!))!){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidImage.rawValue, comment: ""))
            return false
        }else if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidName.rawValue, comment: ""))
            return false
        }else if Phone.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPhnNo.rawValue, comment: ""))
            return false
        }else if Phone.count < 10 || Phone.count > 12{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneLimitExceedError.rawValue, comment: ""))
            return false
        } else if email.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            return false
        }else if !Validation().validateEmailId(emailID: email){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
            return false
        }else  if gender == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.selectGender.rawValue, comment: "") )
            return false
            // }
            //else if !gender.onlyAlphabet {
            //            CommonUtilities.shared.showAlert(message: RegexMessage.invalidAlphabetName.rawValue )
            //            return false
        }
        //        }else if !Validation().validaPhoneNumber(phoneNumber: contact){
        //            CommonUtilities.shared.showAlert(message: RegexMessage.phoneLimitExceedError.rawValue)
        //            return false
        //        }
        return true
    }
    
    
    //MARK: ADD ADDRESS - VALIDATION
    class func validateAddress(name: String, contact: String,country: String, city:String, address : String, streetandhouse : String , postalcode : String)-> Bool{
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidName.rawValue, comment: ""))
            return false
        }else if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidName.rawValue, comment: ""))
            return false
        }else if contact.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPhnNo.rawValue, comment: ""))
            return false
        }else if !Validation().validaPhoneNumber(phoneNumber: contact){
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneLimitExceedError.rawValue, comment: ""))
            return false
        }
        else if address.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidAddress.rawValue, comment: ""))
            return false
        }
        else if streetandhouse.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.streetandHouse.rawValue, comment: ""))
            return false
        }
        else if postalcode.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.postalcode.rawValue, comment: ""))
            return false
        }
        else if city.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCity.rawValue, comment: ""))
            return false
        }
        else if country.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCountry.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    //MARK: ADD REVIEW - VALIDATION
    class func validateReview(review: String,rating: Int) -> Bool{
        if review.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidRating.rawValue, comment: ""))
            return false
        }else if rating == 0{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyRating.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    //    class func validateNewCardFields(name: String, cardNumber: String, expiry: String, cvv: String) -> Bool{
    //        let trimmedString = cardNumber.components(separatedBy: .whitespaces).joined()
    //        if name.trimmingCharacters(in: .whitespaces).isEmpty{
    //            CommonUtilities.shared.showAlert(message: RegexMessage.cardHolderNameError.rawValue)
    //            return false
    //        }else if cardNumber.trimmingCharacters(in: .whitespaces).isEmpty{
    //            CommonUtilities.shared.showAlert(message: RegexMessage.cardNumberError.rawValue)
    //            return false
    //        }else if trimmedString.count != 16{
    //            CommonUtilities.shared.showAlert(message: RegexMessage.invalidCardNumberError.rawValue)
    //            return false
    //        }
    //        else if expiry.trimmingCharacters(in: .whitespaces).isEmpty{
    //            CommonUtilities.shared.showAlert(message: RegexMessage.expiryDateError.rawValue)
    //            return false
    //        }else if cvv.trimmingCharacters(in: .whitespaces).isEmpty{
    //            CommonUtilities.shared.showAlert(message: RegexMessage.invalidCvvError.rawValue)
    //            return false
    //        }
    //        return true
    //    }
}
