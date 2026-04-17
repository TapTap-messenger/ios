// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let authModel = try? JSONDecoder().decode(AuthModel.self, from: jsonData)

import Foundation

// MARK: - AuthModel
struct AuthModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: AuthModelBody?
}

// MARK: - Body
struct AuthModelBody: Codable {
    var id, userID, role, verified: Int?
    var status, wallet: Int?
    var shopLink: String?
    var takenToday: Int?
    var username, email, countryCode, referralCode: String?
    var phone, countryCodePhone, forgotPasswordHash: String?
    var notificationStatus, myPoints: Int?
    var joinBy, myRefrelCode: String?
    var signuptype: Int?
    var facebookID, googleID, selectedCategory: String?
    var isCategoryUpdated, isCategory, otp: Int?
    var country, state: String?
    var isUpdated, created, updated: Int?
    var createdAt, updatedAt, name, bio: String?
    var image: String?
    var categoryids: String?
    var isNotification: Int?
    var token: String?
    var deviceType: Int?
    var deviceToken: String?
    var uniqueId: String?
    var lastLogin: Int?
    
    enum CodingKeys: String, CodingKey {
        case id, lastLogin
        case userID = "userId"
        case role, verified, status, wallet, shopLink, takenToday, username, email, countryCode, referralCode, phone, countryCodePhone, forgotPasswordHash, notificationStatus, myPoints, joinBy, myRefrelCode, signuptype, uniqueId
        case facebookID = "facebookId"
        case googleID = "googleId"
        case selectedCategory, isCategoryUpdated, isCategory, otp, country, state, isUpdated, created, updated, createdAt, updatedAt, name, bio, image, categoryids, isNotification, token, deviceType, deviceToken
    }
    
    //MARK: - DECODE
       init(from decoder: Decoder) throws {
           do {
               let containers = try decoder.container(keyedBy: CodingKeys.self)
               if let value  = try? containers.decode(Int.self, forKey: .id) {
                   id = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .userID) {
                   userID = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .role) {
                   role = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .verified) {
                   verified = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .status) {
                   status = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .lastLogin) {
                   lastLogin = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .wallet) {
                   wallet = value
               }
               if let value  = try? containers.decode(String.self, forKey: .shopLink) {
                   shopLink = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .takenToday) {
                   takenToday = value
               }
               if let value  = try? containers.decode(String.self, forKey: .username) {
                   username = value
               }
               if let value  = try? containers.decode(String.self, forKey: .email) {
                   email = value
               }
               if let value  = try? containers.decode(String.self, forKey: .countryCode) {
                   countryCode = value
               }
               if let value  = try? containers.decode(String.self, forKey: .referralCode) {
                   referralCode = value
               }
               if let value  = try? containers.decode(String.self, forKey: .phone) {
                   phone = value
               }
               if let value  = try? containers.decode(String.self, forKey: .countryCodePhone) {
                   countryCodePhone = value
               }
               if let value  = try? containers.decode(String.self, forKey: .forgotPasswordHash) {
                   forgotPasswordHash = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .notificationStatus) {
                   notificationStatus = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .myPoints) {
                   myPoints = value
               }
               if let value  = try? containers.decode(String.self, forKey: .joinBy) {
                   joinBy = value
               }
               if let value  = try? containers.decode(String.self, forKey: .myRefrelCode) {
                   myRefrelCode = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .signuptype) {
                   signuptype = value
               }
               if let value  = try? containers.decode(String.self, forKey: .facebookID) {
                   facebookID = value
               }
               if let value  = try? containers.decode(String.self, forKey: .googleID) {
                   googleID = value
               }
               if let value  = try? containers.decode(String.self, forKey: .selectedCategory) {
                   selectedCategory = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .isCategoryUpdated) {
                   isCategoryUpdated = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .isCategory) {
                   isCategory = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .otp) {
                   otp = value
               }
               if let value  = try? containers.decode(String.self, forKey: .country) {
                   country = value
               }
               if let value  = try? containers.decode(String.self, forKey: .state) {
                   state = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .isUpdated) {
                   isUpdated = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .created) {
                   created = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .updated) {
                   updated = value
               }
               if let value  = try? containers.decode(String.self, forKey: .createdAt) {
                   createdAt = value
               }
               if let value  = try? containers.decode(String.self, forKey: .updatedAt) {
                   updatedAt = value
               }
               if let value  = try? containers.decode(String.self, forKey: .name) {
                   name = value
               }
               if let value  = try? containers.decode(String.self, forKey: .bio) {
                   bio = value
               }
               if let value  = try? containers.decode(String.self, forKey: .image) {
                   image = value
               }
               if let value  = try? containers.decode(String.self, forKey: .categoryids) {
                   categoryids = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .isNotification) {
                   isNotification = value
               }
               if let value  = try? containers.decode(String.self, forKey: .token) {
                   token = value
               }
               if let value  = try? containers.decode(Int.self, forKey: .deviceType) {
                   deviceType = value
               }
               if let value  = try? containers.decode(String.self, forKey: .deviceToken) {
                   deviceToken = value
               }
               if let value  = try? containers.decode(String.self, forKey: .uniqueId) {
                   uniqueId = value
               }
               
               
           } catch {
               print(error.localizedDescription)
           }
       }
}



struct AppSettingModel: Codable {
    var notificationStatus: Int?
    var groupStatus: Int?
}


// MARK: - AddProductModel
struct AddProductModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: AddProductBody?
}

// MARK: - AddProductBody
struct AddProductBody: Codable {
//    var isApproved, status, isVeg, taxCategoryID: Int?
//    var categoryID, subCategoryID: Int?
//    var otherDescription, image, barcode, barcodeImage: String?
//    var skuImage, model: String?
//    var provisionRate, provision, minimumSellingPrice: Int?
//    var addproductoptions, shipprofile, title, tag: String?
//    var percentageDiscount, length, width, height: Int?
//    var dimensionsUnit, weightUnit, created, updated: Int?
    var id: Int?
//    var name, productcategories, brandName: String?
//    var vendorID: Int?
//    var mrp, description, productguarantee, taxcategory: String?
//    var specificationvalue, categoryspecification, productoptions, weight: String?
//    var country, quantity, productcondition, isavailablecod: String?
//    var deliverytype, sku, productType, updatedAt: String?
//    var createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
//        case isApproved, status, isVeg
//        case taxCategoryID = "taxCategoryId"
//        case categoryID = "categoryId"
//        case subCategoryID = "subCategoryId"
//        case otherDescription, image, barcode, barcodeImage, skuImage, model, provisionRate, provision, minimumSellingPrice, addproductoptions, shipprofile, title, tag, percentageDiscount, length, width, height, dimensionsUnit, weightUnit, created, updated, , name, productcategories, brandName
//        case vendorID = "vendorId"
//        case mrp, description, productguarantee, taxcategory, specificationvalue, categoryspecification, productoptions, weight, country, quantity, productcondition, isavailablecod, deliverytype, sku, productType, updatedAt, createdAt
    }
    

}
// MARK: - Welcome
struct ShippingCountryModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [ShippingCountryModelBody]?
}

// MARK: - Body
struct ShippingCountryModelBody: Codable {
    var id: Int?
    var country, countryCode: String?
}
