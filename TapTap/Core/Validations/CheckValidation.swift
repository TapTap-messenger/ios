//
//  CheckValidation.swift
//  Twirl App
//
//  Created by Danish Hussain on 08/06/21.
//

import UIKit

class CheckValidation {
    
    //MARK: SIGNUP VALIDATION
    class func checkSignUpDetails(name:UITextField,email:UITextField,password:UITextField,confirmPassword:UITextField,phone:UITextField, isAccept:Bool,lblCountryCode:UITextField) -> Bool {
        
        if name.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyName.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if email.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if !email.text!.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if password.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPassword.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if password.text!.count < 8 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.passwordRangeError.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if confirmPassword.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidConfPassword.rawValue, comment: ""), isSuccess: .error)
            return false
        } else if password.text! != confirmPassword.text!{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidConfirmPassword.rawValue, comment: ""), isSuccess: .error)
            return  false
        }else if (lblCountryCode.text?.isEmpty)! || (lblCountryCode.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)!{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCountryCode.rawValue, comment: ""), isSuccess: .error)
            return  false
        }else if phone.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneNumberError.rawValue, comment: ""), isSuccess: .error)
            return  false
        }
        else if phone.text!.count < 6 || phone.text!.count > 16 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneLimitExceedError.rawValue, comment: ""), isSuccess: .error)
            return  false
        }
        else if isAccept == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidTerms.rawValue, comment: ""), isSuccess: .error)
            return  false
        }
        return true
    }
    
    //MARK: LOGIN
    class func loginCheck (email:UITextField,password:UITextField) -> Bool {
        if email.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if !email.text!.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if password.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPassword.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    
    //MARK: FORGOT PASSWORD VALIDATION
    class func forgotPassword(email:UITextField) -> Bool {
        if email.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if !email.text!.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    //MARK: CHANGE PASSWORD VALIDATION
    
    class func checkChangePassword(oldPassword:UITextField,newPassword:UITextField,confirmPassword:UITextField) -> Bool {
        
        if oldPassword.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidOldPassword.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        //        else if oldPassword.text!.count < 6 {
        //            CommonUtilities.shared.showAlert(message: "Password's length should not be less than 6", isSuccess: .error)
        //            return false
        //        }
        else if newPassword.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidNewPassword.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if confirmPassword.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidConfPassword.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if newPassword.text!.count < 8 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.passwordRangeError.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        
        else if newPassword.text! != confirmPassword.text!
        {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidConfirmPassword.rawValue, comment: ""), isSuccess: .error)
            return  false
        }
        return true
    }
    
    
    //MARK: UPDATEPROFILE VALIDATION
    class func checkUpdateProfile(name:UITextField,email:UITextField,danceType:UITextField,bio:UITextView,danceId:String) -> Bool {
        if name.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyName.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if email.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if !email.text!.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if danceType.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyDanceType.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if bio.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyBio.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    //MARK: CHECK CONTACT US
    class func checkContactUs(name:UITextField,email:UITextField,comments:UITextField) -> Bool {
        if name.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyName.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if email.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if !email.text!.isValidEmail {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        else if comments.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyComment.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    
    //MARK: CHECK COMMENT
    class func checkComment(comment:UITextView,postId:Int) -> Bool {
        if comment.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyComment.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    //MARK: CHECK IMAGEUPLOAD
    class func checkImageUpload(image:[UIImage]) -> Bool {
        if image.count == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyMediaFile.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        
        return true
    }
    
    //MARK: ADD POST VALIDATION
    class func checkAddPostDetails(type:String,danceType:UITextField,location:UITextField,description:UITextView,video:ImageStructInfo?) -> Bool {
        
        if danceType.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDanceType.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if location.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyLocation.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if description.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDescription.rawValue, comment: ""), isSuccess: .error)
            return false
            
        }else if video == nil{
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyVidPic.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    
    //MARK: EDIT POST VALIDATION
    class func checkEditPostDetails(danceType:UITextField,location:UITextField,description:UITextView) -> Bool {
        
        if danceType.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDanceType.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if location.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyLocation.rawValue, comment: ""), isSuccess: .error)
            return false
        }else if description.text!.isBlank {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyLocation.rawValue, comment: ""), isSuccess: .error)
            return false
        }
        return true
    }
    
    //MARK: ADD ADDRESS - VALIDATION
    class func validateAddress(name: String,lastName:String, contact: String,country: String, city:String, address : String, state : String , postalcode : String)-> Bool{
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidFirstName.rawValue, comment: ""))
            return false
        }else if lastName.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidSecondName.rawValue, comment: ""))
            return false
        }else if contact.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPhoneNo.rawValue, comment: ""))
            return false
        }
//        else if !Validation().validaPhoneNumber(phoneNumber: contact){
//            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneLimitExceedError.rawValue, comment: ""))
//            return false
//        }
        else if contact.count < 8 || contact.count > 12 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneLimitExceedError.rawValue, comment: ""), isSuccess: .error)
            return  false
        }
        else if address.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidAddress.rawValue, comment: ""))
            return false
        }
        else if state.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidState.rawValue, comment: ""))
            return false
        }
        else if city.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCity.rawValue, comment: ""))
            return false
        }else if postalcode.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidZipCode.rawValue, comment: ""))
            return false
        }
        else if country.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCountry.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    class func validateProductOption(name:String,color:String,size:String) -> Bool {
        if name.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyProductName.rawValue, comment:""))
            return false
        }else if color.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyColorName.rawValue, comment: ""))
            return false
        }else if size.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptySizeName.rawValue, comment: ""))
            return false
        }
        return true
    }
    
}


