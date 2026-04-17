//
//  Constant.swift
//

import UIKit
public typealias parameter = [String:Any]

//let appURL = "http://192.168.1.191:7882/"   // Local App URL
let appURL = "https://app.taptap.chat/"  // Live App URL
//let appURL = "https://devapi.taptap.chat/"  // Dev App URL

//let mailBoxUrl = "https://devmailbox.taptap.chat/" // Dev mailBox URL
let mailBoxUrl = "https://appmailbox.taptap.chat/" // Live mailBox URL

let cryptoAPIUrl = "https://api.taptap.chat/" // Crypto API URL
let cryptoHeaderKey = "m13nwXOw-LnUTkppSOfMBZdFsUmgk8cEIAunuyuJxaI" // Crypto API Header Key

let baseURL = "\(appURL)api/"
let userImageURL = "\(appURL)uploads/user/"
let storyMediaURL = "\(appURL)uploads/stories/"
let imageURL = "\(appURL)api/images/"
let productImgURL = "\(appURL)uploads/product/"
let videoURl = "\(appURL)api/images/"
let Socket_Image_Base_Url = "\(appURL)uploads/chat/"
let reelMediaUrl = "\(appURL)uploads/post/"
let shareUrl = "\(appURL)api/share-product/"
let sharePostUrl = "\(appURL)api/share-post/"
let shareStoryUrl = "\(appURL)api/share-story/"
let inviteGroupUrl = "\(appURL)api/invite-group/"

let AWS_ACCESS_KEY_ID = "your_access_key"
let AWS_SECRET_ACCESS_KEY = "your_secret_key"

let securitykey = "_TapTap@@"
var DEVICE_TOKEN = "iOS_device_token"
let agoraAppId = ""
var channelId  = "testChannelId"
var agoraToken  = "testAgoraToken"
let appName = "Tap tap messenger"
let noInternetConnection = "No Internet Connection Available"
var explorePopup = false
var isJoinGroupLink = false
var joinGroupID : Int?
var isShareExtLink = false


enum Storyboard: String {
    case main = "Main"
    case group = "GroupChat"
    case setting = "Settings"
    case personal = "PersonalUse"
    case liveStream = "LiveStream"
    case payment = "Payments"
}

extension Storyboard {
    var instance: UIStoryboard {
        return UIStoryboard(name: self.rawValue, bundle: nil)
    }
}


enum APIs: String {
    case login = "login"
    case signup = "signup"
    case anonymouslysignup = "anonymouslysignup"
    case anonymouslyLogin = "anonymouslyLogin"
    case signupWithPhone = "signupWithPhone"
    case checkUserName = "checkUserName"
    case verifyOtp = "verifyOtp"
    case resendOtp = "resendOtp"
    case logout = "logout"
    case socialLogin = "socialLogin"
    case generateUniqueId = "generateUniqueId"
    case forgotUniqueId = "forgotUniqueId"
    case verifyForgotOtp = "verifyForgotOtp"
    case changeRole = "changeRole"
    case udate_email_credentials = "udate_email_credentials"
    case update_password_credentails = "update_password_credentails"
    case addUserBySeller = "addUserBySeller"
    case getMyUsers = "getMyUsers"
    case getProfile = "getProfile"
    case editProfile = "editProfile"
    case getOtherUserProfile = "getOtherUserProfile"
    case addFriend = "addFriend"
    case myNetwork = "myNetwork"
    case acceptRequest = "acceptRequest"
    case unfollowFriend = "unfollowFriend"
    case blockList = "blockList"
    case productlisting = "productlisting"
    case ratedItems = "ratedItems"
    case friendList = "friendList"
    case TopUsersListing = "TopUsersListing"
    case TopSellersListing = "TopSellersListing"
    case aboutUs = "aboutUs"
    case termsAndConditions = "termsAndConditions"
    case privacyPolicy = "privacyPolicy"
    case escrowPolicy = "escrowPolicy"
    case taxCategoryadd = "taxCategoryadd"
    case taxCategoryListing = "taxCategoryListing"
    case categoryListing = "categoryListing"
    case businessTaxCategoryListing = "businessTaxCategoryListing"
    case taxCategorydelete = "taxCategorydelete"
    case getallposts = "getallposts"
    case shopDetail = "shopDetail"
    case add_shop_address_detail = "add_shop_address_detail"
    case getShopRating = "getShopRating"
    case businessProductListing = "businessProductListing"
    case uploadStory = "uploadStory"
    case add_general_shop_details = "add_general_shop_details"
    case upload_media = "upload_media"
    case shopListing = "shopListing"
    case get_sales_report = "get_sales_report"
    case get_product_performance_report = "get_product_performance_report"
    case get_product_inventory = "get_product_inventory"
    case salesGraph = "salesGraph"
    case cartItemsListing = "cartItemsListing"
    case addCartItem = "addCartItem"
    case updateCartItem = "updateCartItem"
    case deleteCartItem = "deleteCartItem"
    case placeorder = "placeorder"
    case shippingprofile = "shippingprofile"
    case volumeDiscount = "volumeDiscount"
    case volumeDiscountListing = "volumeDiscountListing"
    case getCountriesByZone = "getCountriesByZone"
    case states = "states"
    case getshippingcountry = "getshippingcountry"
    case marketplaceListing = "marketplaceListing"
    case subCategoryProducts = "subCategoryProducts"
    case productDetail = "productDetail"
    case product = "product" 
    case orderListing = "orderListing"
    case deleteProduct = "deleteProduct"
    case returnorder = "returnorder"
    case acceptReturnOrder = "accpetReturnOrder"
    case cancelorder = "cancelorder"
    case productDetails = "productDetails"
    case amountAccColor = "amountAccColor"
    case addProductFav = "addProductFav"
    case addshopFav = "addshopFav"
    case myFavProducts = "myFavProducts"
    case myFavShops = "myFavShops"
    case orderreturnlisting = "orderreturnlisting"
    case latestOffer = "latestOffer"
    case addCard = "addCard"
    case allCards = "allCards"
    case deleteCard = "deleteCard"
    case emptyCart = "emptyCart"
    case addAddress = "addAddress"
    case AddressListing = "AddressListing"
    case deleteAddress = "deleteAddress"
    case updateAddress = "updateAddress"
    case setDefaultUserAddress = "setDefaultUserAddress"
    case categoryrequestadd = "categoryrequestadd"
    case categoryRequestList = "categoryRequestList"
    case getUserList  = "getUserList"
    case deliveryOptionList = "deliveryOptionList"
    case ordercancellisting = "ordercancellisting"
    case addproductoptions = "addproductoptions"
    case productoptionslisting = "productoptionslisting"
    case producttagslisting = "producttagslisting"
    case addTagsOptions = "addTagsOptions"
    case storyListing = "storyListing"
    case friendRequestCount = "friendRequestCount"
    case addpost = "addpost"
    case deletePost = "deletePost"
    case updatedHomeSelectedCategory  = "updatedHomeSelectedCategory"
    case getHomeSelectedParentCatgeory = "getHomeSelectedParentCatgeory"
    case homeSelectedCategory = "homeSelectedCategory"
    case addShopRating = "addShopRating"
    case specialoffersadd = "specialoffersadd"
    case specialofferlisting = "specialofferlisting"
    case specialoffersdelete = "specialoffersdelete"
    case specialoffersupdate = "specialoffersupdate"
    case getState = "states?country_code="
    case forgotPassword = "forgotPassword"
    case similarProduct  = "similarProduct"
    case imageUpload = "imageUpload"
    case getMediaLinkDoc = "getMediaLinkDoc"
    case updateOrderStatus = "updateOrderStatus"
    case updateReceivedStatus = "updateReceivedStatus"
    case escrow = "escrow"
    case addProductReview = "addProductReview"
    case storyViewInfo = "storyViewInfo"
    case deleteStory = "deleteStory"
    case reportPost = "reportPost"
    case reportUser = "reportUser"
    case deleteUser = "deleteUser"
    case sendCoinPush = "sendCoinPush"
    case storySendCoin = "storySendCoin"
    case clearBadgeCount = "clearBadgeCount"
    case getRtmToken = "getRtmToken"
}

enum dateFormat: String {
    case fullDate                  = "MM_dd_yy_HH:mm:ss.SS"
    case MonthDayYear              = "MMM d, yyyy"
    case MonthDay                  = "MMM dd EEE"
    case DateAndTime               = "dd/M/yyyy hh:mm a"
    case TimeWithAMorPMandMonthDay = "hh:mm a MMM dd EEE"
    case TimeWithAMorPMandDate     = "hh:mm a MMM d, yyyy"
    case dateTimeFormat            = "yyyy-MM-dd'T'HH:mm:ssZ"
    case yearMonthFormat           = "yyyy-MM-dd"
    case slashDate                 = "dd/MM/yyyy"
    case timeAmPm                  = "hh:mm a"
}

enum Services: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}


var rootVC: UIViewController? { 
    get {
        return UIApplication.shared.windows.first?.rootViewController
    } set {
        UIApplication.shared.windows.first?.rootViewController = newValue
    }
}



enum DefaultKeys: String {
    case authKey
    case userDetails
    case autoLogin
    case deviceToken
    case voip
    case defaultEmoji
    case userTOTP
    case cryptoData
    case cryptoInUSD
    case lastBNBBalance
    case lastWalletBalance
    case settings
    case cryptoHeaderToken
}

var rootController1:UIViewController? {
    if let window =  UIApplication.shared.windows.first(where: { $0.isKeyWindow}) {
        return window.rootViewController
    }
    return UIViewController()
}



//MARK: REGEX - MESSAGE
enum RegexMessage: String {
    
    case emptyReason = "Please enter reason"
    case invalidDatefrom = "Please select date from"
    case invalidSearchName = "Please enter the name of product"
    case invalidDateTo = "Please select date to"
    case addReviewError = "Review added already"
    case emptyReview = "Please enter review"
    case invalidCardID = "Please select card"
    case emptySizeName = "Please add size"
    case emptyColorName = "Please add color"
    case emptyProductName = "Please select product"
    case invalidPhoneNo   = "Please enter phone number"
    case emptyProfileName = "Please enter profile name"
    case emptyImageLogo = "Please upload logo"
    case emptyCatName = "Please enter category name"
    case emptyParentCat = "Please select parent category"
    case invalidGenerally = "Please fill all details in generally first"
    case invalidPickUp = "Please fill all details in pick-up address first"
    case invalidSalePrice = "Please enter minimum sale price"
    case invalidVideoDuration = "Video should not be more than 60 seconds"
    case invalidVideoDuration30 = "Video should not be more than 30 seconds"
    case emptyOtp = "Please enter OTP"
    case invalidOtp = "Please enter valid OTP"
    case OtpSuccess = "OTP verify successfullly"
    case oldpass = "old password dosen't match"
    case ResendOtp = "OTP Re-Sent Successfully. New OTP is 1111"
    case startDate = "Please enter start date"
    case endDate = "Please enter end date"
    case invalidImage = "Please select image"
    case invalidAddress = "Please enter address"
    case streetandHouse = "Please enter street & house number"
    case invalidCountryCode = "Please select country code."
    case invalidCountry = "Please enter country"
    case invalidPassword = "Please enter password."
    case invalidConfirmError = "Please enter account number"
    case passwordRangeError = "Password length should be minimum 8 characters and maximum of 15 characters."
    case invalidOldPassword = "Please enter old password"
    case invalidNewPassword = "Please enter new password"
    case invalidConfPassword = "Please enter confirm password."
    case enterMessage = "Please enter message"
    case enterSubject = "Please enter subject"
    case invalidCode = "Please enter valid code"
    case invalidCity = "Please enter city"
    case invalidState = "Please enter state"
    case postalcode  = "Please enter postal code"
    case invalidName = "Please enter username"
    case notAvailbleName = "Username Already Taken"
    case invalidFirstName = "Please enter first name"
    case invalidSecondName = "Please enter second name"
    case selectGender  = "please select your gender"
    case invalidAlphabetName = "Please enter valid name"
    case invalidRating = "Please add your review"
    case emptyRating = "Please add your rating"
    case invalidZipCode = "Please enter zipcode"
    case invalidPinCode = "Please enter pincode"
    case invalidEmail = "Please enter valid email"
    case invalidOldEmail = "Please enter valid old email"
    case invalidPhnNo = "Please enter mobile number"
    case shopName = "Please enter shop name"
    case shopAddress = "Please enter shop address"
    case shopNumber = "Please enter shop number"
    case invalidCardNo = "Please enter card number"
    case phoneNumberError = "Please enter phone number."
    case phoneLimitExceedError = "Please enter valid phone number."
    case InvalidcardNmber = "Card number must be 16 digits"
    case AccountNolimitError = "Account number must be 16 digits"
    case invalidTerms = "Please accept terms and conditions"
    case invalidConfirmPassword = "Password and confirm password doesn't match"
    case regionSelect = "Please select region"
    case invalidPostCode = "Plase select post code"
    case profileUpdate = "Profile updated successfully"
    case strongPasswordError = "Password must be at least 8 characters long, contaning a lower case, upper case, symbol and special character"
    case oldEmail = "Please enter old email."
    case oldPassword = "Please enter  old password"
    case enetrNewEamilAddress = "Please enter new email address"
    case invalidUserCount = "Please select atleast one user."
    case invalidProductName = "Please enter product name"
    case invalidProductType = "Please enter product type"
    case invalidBrandName = "Please enter brand name"
    case invalidProductCategory = "Please select product category"
    case invalidProductSubCategory = "Please select product sub-category"
    case invalidTaxCategory = "Please select tax category"
    case invalidDescription = "Please enter description"
    case invalidProvisionRate = "Please enter provision rate"
    case invalidProductGDay = "Please enter product guarantee days"
    case invalidWeight = "Please enter weight"
    case invalidQuantity = "Please enter Quantity"
    case invalidProductCondition = "Please select product condition"
    case invalidProductCOD = "Please select product available for quantity"
    case invalidProductTags = "Please enter product tag"
    case invalidProductOptions = "Please select product options"
    case emptytags = "Please enter tag"
    case productAddedSuccess = "Product added successfully"
    case incompleteInitial = "Please fill initial setup"
    case incompleteAttribute = "Please fill attributes and specifications"
    case incompleteShip = "Please fill ship details"
    case incompleteMedia = "Please upload photo"
    case incompleteDuration = "Please complete duration"
    case msgSendSuccess = "Comment sent successfully"
    case emptyMsg = "Please write a message to send"
    case emptyName = "Please enter username."
    case invalidNameError = "The username must not contain special characters, umlauts, or spaces."
    case emptyEmail = "Please enter email."
    case emptyDanceType = "Please choose dance type"
    case emptyBio = "Please enter bio"
    case emptyComment = "Please enter comment"
    case emptyMediaFile = "Please select at-least one media file image or video"
    case invalidDanceType = "Please select your dance type."
    case emptyLocation = "Please enter location."
    case emptyVidPic = "Please Upload video or image."
    case emptyCvv = "Please enter cvv"
    case orderPlaceSuccess = "Order placed successfully"
    case clearChat = "Are you sure want to clear chat?"
    case deleteMsg = "Are you sure you want to delete this message?"
    case logOut = "Are you sure want to logout?"
    case deleteAccount = "Are you sure you want to permanently delete your account?"
    case deletePost = "Are you sure you want to delete this post?"
    case minimumThreeCat = "Please select minimum three category "
}

extension Notification.Name {
    static let audioPlayerDidFinishPlaying = Notification.Name("audioPlayerDidFinishPlaying")
    static let handleAudioPlayerDidStartedPlaying = Notification.Name("handleAudioPlayerDidStartedPlaying")
}

func rootToSelectedTab(tab:Int) {
    let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
    let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
    redViewController.selectedIndex = tab
    let nav = UINavigationController.init(rootViewController: redViewController)
    nav.isNavigationBarHidden = true
    UIApplication.shared.windows.first?.rootViewController = nav
}
