

import Foundation
import UIKit

class AuthViewModel : NSObject {
    
    //  MARK: - AddUserBySeller
    func addUserBySellerApi(username:String ,name:String, email: String, password: String,phone:String,countryCode:Int,country:String,state:String,  onsuccess: @escaping(()->())) {
      //  if CheckValidations.validateSignUp(name: username, email: email,  password: password, confirmPassword: password, isTermAccepted: true ) {
            let postParam = [ "username": username,"name":name,"email":email,"password":password,"phone":phone,"countryCode":countryCode,"state":state,"country":country] as [String : Any]
            WebService.service(APIs.addUserBySeller, param: postParam, service: .post, showHud: true){
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        //}
    }
    
    //MARK: - Check UserName API
    func checkUserName(username: String,onSuccess:@escaping(Bool)->()){
        let params = ["username": username,"securitykey": securitykey]
        WebService.service(.checkUserName,param: params,service: .post,showHud: false) { [weak self] (Response:CheckUserNameModel, data, json ) in
            guard let _ = self else { return }
            onSuccess(Response.body?.available ?? true)
        }
    }
    
    
    //MARK: - SIGNUP API
    func signupApi(username: String, profileImage: UIImage, email: String, password: String,confirmPassword: String,isTermAccepted: Bool, onsuccess: @escaping((AuthModelBody?)->()) ) {
        if CheckValidations.validateSignUp(image: profileImage, name: username, email: email,  password: password, confirmPassword: confirmPassword, isTermAccepted: isTermAccepted ) {
            var userType = 1
            var token = Store.deviceToken ?? ""
            var pushKitToken = Store.pushKitToken ?? ""
            if pushKitToken == "" {
                pushKitToken = "simulator error"
            }
            if token == "" {
                token = "simulator error"
            }
            
            if selectType == "seller" {
                userType = 3
            } else {
                userType = 1
            }
            
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imgStruct = ImageStructInfo(fileName: "Img\(date).jpeg", type: "jpeg", data: profileImage.toData(), key: "image")
            
            let postParam = ["image": imgStruct, "username": username, "email": email, "password": password, "deviceType": 2, "deviceToken": token, "pushKitToken": pushKitToken, "role": userType] as [String : Any]
            
            WebService.service(APIs.signup, param: postParam, service: .post, showHud: true) { [weak self]
                (modeldata: AuthModel, data, json) in
                guard let _ =  self else { return }
                Store.userDetails = modeldata.body
                Store.authKey = modeldata.body?.token
                onsuccess(modeldata.body)
            }
        }
    }
    
    func signupWithPhone(profileImage: UIImage,countryCode: String,phone: String,isTermSelected: Bool, onsuccess: @escaping((AuthModelBody?)->()) ) {
        
        if phone.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPhnNo.rawValue, comment: ""))
        }
        else if phone.count < 9 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneNumberError.rawValue, comment: ""))
        } else if isTermSelected == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidTerms.rawValue, comment: ""))
            
        } else  {
            var userType = 1
            var token = Store.deviceToken ?? ""
            var pushKitToken = Store.pushKitToken ?? ""
            if pushKitToken == "" {
                pushKitToken = "simulator error"
            }
            if token == "" {
                token = "simulator error"
            }
            if selectType == "seller" {
                userType = 3
            } else {
                userType = 1
            }
           
            //let formatter = DateFormatter()
            //formatter.dateFormat = dateFormat.fullDate.rawValue
            //let date = formatter.string(from: Date())
            //let imgStruct = ImageStructInfo(fileName: "Img\(date).jpeg", type: "jpeg", data: profileImage.toData(), key: "image")
            
            let postParam = ["isLogin":"2","countryCode": countryCode.trimWhiteSpace, "phone": phone,"role":userType,"deviceType": 2,"deviceToken": token,"pushKitToken":pushKitToken] as [String : Any]
            //"image":imgStruct,
            WebService.service(APIs.signupWithPhone, param: postParam, service: .post, showHud: true)  {
                (modeldata: AuthModel, data, json) in
                Store.userDetails = modeldata.body
                Store.authKey = modeldata.body?.token
                onsuccess(modeldata.body)
            }
        }
    }
    
    //MARK: - LOGIN API
    func loginApi(email: String,password: String,onsuccess: @escaping((AuthModelBody?)->())){
        if CheckValidations.validateLogin(email: email, password: password) {
            //var userType = 1
            var token = Store.deviceToken ?? ""
            var pushKitToken = Store.pushKitToken ?? ""
            if pushKitToken == ""{
                pushKitToken = "simulator error"
            }
            if token == "" {
                token = "simulator error"
            }
//            if  selectType == "seller" {
//                userType = 3
//            }  else {
//                userType = 1
//            }
            let postParam = [ "email" :email , "password" : password,"deviceType":2 ,"deviceToken" : token,"pushKitToken":pushKitToken] as [String : Any]
            //"role":userType
            WebService.service(APIs.login, param: postParam, service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                Store.userDetails = modeldata.body
                Store.authKey = modeldata.body?.token
                onsuccess(modeldata.body)
            }
        }
    }
    
    //MARK: Social login
    func socialLoginApi(socialId:String,socialType:Int,name:String,email:String,onsuccess: @escaping((AuthModelBody?)->())){
        var  userType = 1
        var token = Store.deviceToken ?? ""
        var pushKitToken = Store.pushKitToken ?? ""
        if pushKitToken == ""{
            pushKitToken = "simulator error"
        }
        
        if token == "" {
            token = "simulator error"
        }
        
        if  selectType == "seller" {
            userType = 3
        } else {
            userType = 1
        }
        
        let postparam = ["socialId":socialId,"deviceType":2,"deviceToken":token,"role":userType,"socialType":socialType,"name":name,"email":email,"pushKitToken":pushKitToken] as [String : Any]
        
        WebService.service(APIs.socialLogin, param: postparam, service: .post, showHud: true){
            (modeldata: AuthModel, data, json) in
            Store.userDetails = modeldata.body
            Store.autoLogin = true
            Store.authKey = modeldata.body?.token
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: Login with Number
    func loginWithNumberApi(countryCode: String,phone: String,onsuccess: @escaping((AuthModelBody?)->())){
        if phone.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPhnNo.rawValue, comment: ""))
        } else if phone.count < 9 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneNumberError.rawValue, comment: ""))
        } else  {
            var  userType = 1
            var token = Store.deviceToken ?? ""
            if token == "" {
                token = "simulator error"
            }
            var pushKitToken = Store.pushKitToken ?? ""
            if pushKitToken == ""{
                pushKitToken = "simulator error"
            }
            
            if selectType == "seller" {
                userType = 3
            } else {
                userType = 1
            }
            let postParam = [ "isLogin":"1","countryCode":countryCode.trimWhiteSpace,"phone":phone,"deviceType":2 ,"deviceToken" : token,"role":userType,"pushKitToken":pushKitToken] as [String : Any]
            
            WebService.service(APIs.signupWithPhone, param: postParam, service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                Store.userDetails = modeldata.body
                Store.authKey = modeldata.body?.token
                onsuccess(modeldata.body)
            }
        }
    }
    
    //MARK: - FORGOT PASSWORD
    func forGotpassword(email:String,role:Int,onsuccess: @escaping(()->())) {
        if CheckValidations.validateForgot(email: email ) {
            if email == "" {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
            } else {
                let postParam = [ "email" :email,"role":role] as [String : Any]
                WebService.service(APIs.forgotPassword, param: postParam, service: .put, showHud: true){
                    (modeldata: AuthModel, data, json) in
                    onsuccess()
                }
            }
        }
    }
    
    // MARK: - OTP VERIFY
    func otpVerifyaApi(email: String ,otp:String,onsuccess: @escaping(()->())){
        var postParam : parameter = ["otp":otp]
        if email != "" {
            postParam["email"] = email
        }
        WebService.service(APIs.verifyOtp, param: postParam, service: .put, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    
    // MARK: - OTP Resend
    func otpResendApi(type: String,onsuccess: @escaping(()->())) {
        let params = ["type": type]
        WebService.service(APIs.resendOtp,param: params, service: .put, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    
    //    //MARK: - LOGOUT
    func logOutApi(onsuccess: @escaping(()->())){
        let postParam = ["deviceType": 2, "deviceToken": Store.userDetails?.token ?? ""] as [String : Any]
        WebService.service(APIs.logout, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    // MARK: - GET PROFILE
    func getProfile (onsuccess: @escaping((ProfileModelBody?)->())) {
        WebService.service(APIs.getProfile,  service: .get, showHud: true){
            (modeldata: ProfileModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - EDIT PROFILE
    func editProfileApi(name: String, updatePhoto: Bool, image: UIImage ,bio:String,email:String,phone:String,onsuccess: @escaping((ProfileModelBody?)->())) {
        
        
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidName.rawValue, comment: ""))
            
            //}else if bio.trimmingCharacters(in: .whitespaces).isEmpty {
            //            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidDescription.rawValue, comment: ""))
        } else if !name.isAlphanumeric {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidNameError.rawValue, comment: ""))
           
        } else {
            
            var postParam : parameter = ["name":name,"bio":bio,"phone":phone]
            
            if updatePhoto {
                let formatter = DateFormatter()
                formatter.dateFormat = dateFormat.fullDate.rawValue
                let date = formatter.string(from: Date())
                let imageInfo : ImageStructInfo
                imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data: image.toData(), key: "image")
                postParam["image"] = imageInfo
                
            }
            
            if let storeEmail = Store.userDetails?.email, storeEmail != "" {
                if email.trimmingCharacters(in: .whitespaces) != storeEmail.trimmingCharacters(in: .whitespaces) {
                    postParam["email"] = email.trimmingCharacters(in: .whitespaces)
                }
            } else {
                postParam["email"] = email.trimmingCharacters(in: .whitespaces)
            }
            
            
            WebService.service(APIs.editProfile, param: postParam, service: .put, showHud: true) {
                (modeldata: ProfileModel, data, json) in
                onsuccess(modeldata.body)
            }
        }
    }
    
    //MARK: - ABOUT US
    func aboutUs(onsuccess: @escaping((AboutUsModelBody?)->())) {
        WebService.service(APIs.aboutUs,  service: .get, showHud: true){
            (modeldata: AboutUsModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: - escrow Policy
    func escrowPolicy(onsuccess: @escaping((AboutUsModelBody?)->())) {
        WebService.service(APIs.escrowPolicy,  service: .get, showHud: true) {
            (modeldata: AboutUsModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: - TERMS and Conditions
    func termsAndConditionsoutUs(onsuccess: @escaping((AboutUsModelBody?)->())) {
        WebService.service(APIs.termsAndConditions,  service: .get, showHud: true) {
            (modeldata: AboutUsModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: - PRIVACY POLICY
    func privacyPolicy(onsuccess: @escaping((AboutUsModelBody?)->())) {
        WebService.service(APIs.privacyPolicy,  service: .get, showHud: true) {
            (modeldata: AboutUsModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - UPDATE  -------------------------------------------------------------------------
    func updateEmailApi(old_email: String ,email: String ,password:String,onsuccess: @escaping(()->())) {
        if old_email == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.oldEmail.rawValue, comment: "") )
        } else if !Validation().validateEmailId(emailID: old_email) {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidOldEmail.rawValue, comment: ""))
        } else if email == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.enetrNewEamilAddress.rawValue, comment: "") )
        } else if !Validation().validateEmailId(emailID: email) {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidEmail.rawValue, comment: ""))
        } else if password == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidOldPassword.rawValue, comment: "") )
        } else {
            let postParam = [ "old_email" :old_email,"email":email,"password":password]
            print(postParam)
            WebService.service(APIs.udate_email_credentials, param: postParam, service: .put, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        }
    }
    
    // MARK: - updatePasswordApi
    func updatePasswordApi(email: String ,old_password: String ,password:String,onsuccess: @escaping(()->())) {
        if email == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyEmail.rawValue, comment: ""))
        } else if old_password == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.oldPassword.rawValue, comment: ""))
        } else if password == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPassword.rawValue, comment: ""))
        } else {
            let postParam = ["email" :email,"old_password":old_password,"password":password] as [String : Any]
            print(postParam)
            WebService.service(APIs.update_password_credentails, param: postParam, service: .put, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        }
    }
    
    //  -----------------------------------------------------------------------------------------
    //MARK: - GET OTHER PROFILE
    func getOtherProfile(id: Int, showLoader: Bool = true ,onsuccess: @escaping((GetOtherProfileViewModelBody?)->())){
        let postParam = ["id" :id]
        WebService.service(APIs.getOtherUserProfile, param: postParam, service: .post, showHud: showLoader) {
            (modeldata: GetOtherProfileViewModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: AddfriendAPI
    func addFriendAPI(userId: Int, status: Int, onSuccess: @escaping(()->())){
        let postParam = [ "userId" :userId,"status":status]
        WebService.service(.addFriend,param: postParam,service: .post) { (resp: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    
    //MARK: - Delete API
    func deleteAPI(id: Int, onsuccess: @escaping((GetOtherProfileViewModelBody?)->())) {
        let postParam = ["postId" :id]
        WebService.service(APIs.deletePost, param: postParam, service: .post, showHud: true) {
            (modeldata: GetOtherProfileViewModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - GET FRIEND LIST
    func getFriendList(onsuccess: @escaping(([FriendListModelBody]?)->())) {
        WebService.service(APIs.friendList,  service: .get, showHud: true) {
            (modeldata: FriendListModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - ADD POST
    func addPostImage(media: UIImage, mediatype: Int, groupId: Int? = nil, onsuccess: @escaping(()->())) {
        
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat.fullDate.rawValue
        let date = formatter.string(from: Date())
        let imageInfo : ImageStructInfo
        imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "image/jpeg", data: media.toData(), key: "media")
        
        var postParam = ["media":imageInfo,"mediatype":mediatype] as [String : Any]
        
        if let groupId {
            postParam["groupId"] = groupId
        }
        
        WebService.service(APIs.addpost, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: - ADD Video
    func addPostVideo(media: URL, mediatype: Int, groupId: Int? = nil, onsuccess: @escaping(()->())) {
        
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat.fullDate.rawValue
        let date = formatter.string(from: Date())
        let imageInfo : ImageStructInfo
        do {
            let videoData: Data = try Data(contentsOf: media, options: Data.ReadingOptions.alwaysMapped)
            imageInfo = ImageStructInfo.init(fileName: "video\(date).mp4", type:"video/mp4", data: videoData, key: "media")
            var postParam = ["media":imageInfo,"mediatype":mediatype] as [String : Any]
            
            if let groupId {
                postParam["groupId"] = groupId
            }
            
            WebService.service(APIs.addpost, param: postParam, service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        } catch {
            print("Unable to load data: \(error.localizedDescription)")
        }
    }
    
    
    //MARK: give rating
    func giveRating(shopId: Int ,rating:Int,onsuccess: @escaping(()->())) {
        let postParam = ["shopId":shopId,"rating":rating]
        WebService.service(APIs.addShopRating, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: Advance Search API
    var advanceSearchBody : [AdvanceSearchBody]?
    func advanceSearchAPI(msgType:Int,user2Id:Int,onsuccess: @escaping(()->())) {
        let params = ["msgType":msgType,"user2Id":user2Id]
        WebService.service(APIs.getMediaLinkDoc,param: params,service: .post) { (resp: AdvanceSearchModel, DATA, JSON ) in
            self.advanceSearchBody = resp.body ?? []
            onsuccess()
        }
    }
    
    // MARK: Reset Password
    func resetPassword(oldPass:String, newPass: String,onSuccess: @escaping(() -> ())) {
        if oldPass.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.oldPassword.rawValue, comment: ""))
        } else if newPass.trimmingCharacters(in: .whitespaces).isEmpty == true  {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidNewPassword.rawValue, comment: ""))
        } else {
            let params = ["old_password":oldPass,"password":newPass]
            WebService.service(APIs.update_password_credentails,param: params,service: .post) { (resp: NewCommonModel, data, json ) in
                onSuccess()
            }
        }
    }
    
    //MARK: Frind Request List API
    var friendReqBody: [FriendReqBody]?
    func getFriendReqListAPI(onSuccess:@escaping(() -> Void)) {
        WebService.service(APIs.myNetwork,service: .get) { (resp: FriendReqModel, data, json ) in
            self.friendReqBody = resp.body?.reversed()
            onSuccess()
        }
    }
    
    //MARK: Accept Reject Request API
    func acceptRejectFriendReqAPI(userID: String, status:Int, onSuccess:@escaping(() -> Void)) {
        //accept>>> 2 , reject>>> 3,
        let params : parameter = ["userId": userID,"status": status]
        WebService.service(.acceptRequest,param: params,service: .post) { (resp: NewCommonModel, data, json ) in
            onSuccess()
        }
    }
    
    //MARK: Unfollow User API
    func unfollowUserAPI(userId: Int, onSuccess:@escaping(() -> Void)) {
        let params = ["userId":userId]
        WebService.service(.unfollowFriend,param: params,service: .post) { (resp: NewCommonModel, data, json ) in
            onSuccess()
        }
    }
    
    //MARK: Block user list API
    var blockListBody : [BlockedListBody]?
    func blockUserListing(onSuccess:@escaping(() -> Void)) {
        WebService.service(.blockList,service: .post) { (resp: BlockedListModel, data, json ) in
            self.blockListBody = resp.body
            onSuccess()
        }
    }
    
    //MARK: Get Unique Code API
    var uniqueCodeBody: UniqueCodeBody?
    func getUniqueCodeAPI(onSuccess:@escaping(() -> Void)) {
        WebService.service(.generateUniqueId,service: .post) { (resp: UniqueCodeModel, data, json ) in
            self.uniqueCodeBody = resp.body
            onSuccess()
        }
    }
    
    //MARK: Anonymously SignUp API
    func anonymouslySignupApi(userId:Int,updatedUniqueId:String,username: String, profileImage: UIImage,email: String,  countryCode:String,phone:String,onsuccess: @escaping(()->()) ) {
        var userType = 1
        var token = Store.deviceToken ?? ""
        var pushKitToken = Store.pushKitToken ?? ""
        if pushKitToken == ""{
            pushKitToken = "simulator error"
        }
        if token == "" {
            token = "simulator error"
        }
        if  selectType == "seller" {
            userType = 3
        }
        else {
            userType = 1
        }
        
        //            let formatter = DateFormatter()
        //            formatter.dateFormat = dateFormat.fullDate.rawValue
        //            let date = formatter.string(from: Date())
        //            let imgStruct = ImageStructInfo(fileName: "Img\(date).jpeg", type: "jpeg", data: profileImage.toData(), key: "image")
        
        let postParam = ["userId": userId,"updatedUniqueId":updatedUniqueId,  "deviceType": 2,"deviceToken": token,"pushKitToken":pushKitToken,"role":userType] as [String : Any]
        //"email": email,,"phone":phone,"countryCode":countryCode "username": username,,"image":imgStruct
        WebService.service(APIs.anonymouslysignup, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            Store.userDetails = modeldata.body
            Store.authKey = modeldata.body?.token
            onsuccess()
        }
    }
    
    //MARK: anonymously Login API
    func anonymouslyLoginApi(uniqueId:String,onsuccess: @escaping(()->())) {
        var token = Store.deviceToken ?? ""
        var pushKitToken = Store.pushKitToken ?? ""
        if pushKitToken == "" {
            pushKitToken = "simulator error"
        }
        
        if token == "" {
            token = "simulator error"
        }
        
        let postParam = ["uniqueId": uniqueId, "deviceType": 2,"deviceToken": token,"pushKitToken":pushKitToken] as [String : Any]
        WebService.service(APIs.anonymouslyLogin, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            Store.userDetails = modeldata.body
            Store.authKey = modeldata.body?.token
            onsuccess()
        }
    }
    
    //MARK: Anonymous Forgot API
    func anonymousForgotAPI(email: String,onSuccess: @escaping(()->())) {
        let params = ["email": email]
        WebService.service(.forgotUniqueId,param: params,service: .post){
            (modeldata: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    
    //MARK: Forgot OTP Verify API
    func forgotOTPVerifyAPI(otp: Int,email: String,onSuccess: @escaping((String, String)->())) {
        let params : parameter = ["otp": otp,"email":email]
        WebService.service(.verifyForgotOtp,param: params,service: .post){
            (modeldata: AuthModel, data, json) in
            onSuccess(modeldata.body?.uniqueId ?? "", modeldata.body?.username ?? "")
        }
    }
    
    // MARK: Change Role API
    func changeRoleAPI(role: Int,onSuccess: @escaping (()->())) {
        let param = ["role": role] 
        WebService.service(.changeRole,param: param,service: .put) { (modeldata: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    //MARK: Delete Account API
    func deleteAccountAPI(onSuccess: @escaping (()->())){
        WebService.service(.deleteUser,service: .delete) { (modeldata: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    
    
    
}
