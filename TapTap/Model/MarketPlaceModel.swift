//
//  MarketPlaceModel.swift
//  TapTap
//
//  Created by cqlm2 on 29/03/24.
//

import Foundation
// MARK: - MarketPlaceModel
struct MarketPlaceModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: MarketPlaceBody?
}

// MARK: - Body
struct MarketPlaceBody: Codable {
    var user: UserProfileDetails?
    var banner: [Banner]?
    var selectedCategories: [SelectedCategory]?
    var latestOffers: [LatestOffer]?
}

// MARK: - Banner
struct Banner: Codable {
    var id, status: Int?
    var image: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?
}

// MARK: - SelectedCategory
struct SelectedCategory: Codable {
    var id: Int?
    var name: String?
    var image: String?
}

// MARK: - User
struct UserProfileDetails: Codable {
    var id: Int?
    var role, verified, status, wallet: Int?
    var shopLink: String?
    var takenToday: Int?
    var username, email, password, countryCode: String?
    var referralCode, phone, countryCodePhone, forgotPasswordHash: String?
    var notificationStatus, myPoints: Int?
    var joinBy, myRefrelCode: String?
    var signuptype: Int?
    var facebookID, googleID, selectedCategory: String?
    var isCategoryUpdated, isCategory, otp: Int?
    var country, state: String?
    var isUpdated, created, updated: Int?
    var createdAt, updatedAt: String?
    var userImage: String?


    enum CodingKeys: String, CodingKey {
        case id, userImage
        case role, verified, status, wallet, shopLink, takenToday, username, email, password, countryCode, referralCode, phone, countryCodePhone, forgotPasswordHash, notificationStatus, myPoints, joinBy, myRefrelCode, signuptype
        case facebookID = "facebookId"
        case googleID = "googleId"
        case selectedCategory, isCategoryUpdated, isCategory, otp, country, state, isUpdated, created, updated, createdAt, updatedAt
    }
}


// MARK: - LatestOffer
struct LatestOffer: Codable {
    var id, isApproved, status, isVeg: Int?
    var taxCategoryID, vendorID, categoryID, subCategoryID: Int?
    var quantity: Int?
    var name, description, otherDescription: String?
    var image: String?
    var barcode, barcodeImage, sku, taxcategory: String?
    var skuImage, brandName, model: String?
    var productType, provisionRate, provision: Int?
    var mrp, minimumSellingPrice, productguarantee, productcategories: String?
    var specificationvalue, categoryspecification: String?
    //var productoptions: Productoptions?
    var addproductoptions, shipprofile, title: String?
   // var productcondition: Productcondition?
    var isavailablecod: Int?
    var deliverytype, country, tag: String?
    var percentageDiscount: Int?
    var length, width, height: String?
    var dimensionsUnit: Int?
    var weight: String?
    var weightUnit, created, updated: Int?
    var createdAt, updatedAt, sellerName: String?
    var isFav, favCount: Int?
    var volumeDiscount: String?
    var volumeDiscountCreated: Int?
    var volumeDiscountQuantity, specialOffer: String?
    var specialOfferstartDate, specialOfferCreated, specialOfferendDate, volumeDiscountendDate: Int?
    var volumeDiscountstartDate: Int?
  //  var categoryName: CategoryName?
    var subCategoryName: String?
    var cartQty: Int?
    var avgRating: String?
    var netamount: Double?
    var commanDate: Int?

    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg
        case taxCategoryID = "taxCategoryId"
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case subCategoryID = "subCategoryId"
        case quantity, name, description, otherDescription, image, barcode, barcodeImage, sku, taxcategory, skuImage, brandName, model, productType, provisionRate, provision, mrp, minimumSellingPrice, productguarantee, productcategories, specificationvalue, categoryspecification, addproductoptions, shipprofile, title, isavailablecod, deliverytype, country, tag, percentageDiscount, length, width, height, dimensionsUnit, weight, weightUnit, created, updated, createdAt, updatedAt, sellerName, isFav, favCount
        case volumeDiscount = "VolumeDiscount"
        case volumeDiscountCreated = "VolumeDiscountCreated"
        case volumeDiscountQuantity = "VolumeDiscountQuantity"
        case specialOffer, specialOfferstartDate, specialOfferCreated, specialOfferendDate
        case volumeDiscountendDate = "VolumeDiscountendDate"
        case volumeDiscountstartDate = "VolumeDiscountstartDate"
        case  subCategoryName, cartQty, avgRating, netamount, commanDate
        //categoryName,productcondition,productoptions
    }
}



// MARK: - CategoryModel
struct CategoryModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: CategoryModelData?
}

struct CategoryModelData: Codable {
    var categories: [CategoryBody]?
    var currentPage, pageSize, totalPages : Int?
}
// MARK: - CategoryBody
struct CategoryBody: Codable {
    var id, status, parentID: Int?
    var name: String?
    var image: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?
    var hierarchyLevel: Int?

    enum CodingKeys: String, CodingKey {
        case id, status
        case parentID = "parentId"
        case name, image, created, updated, createdAt, updatedAt, hierarchyLevel
    }
}


// MARK: - SubCategoryModel
struct SubCategoryModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: SubCategoryModelData?
}
struct SubCategoryModelData: Codable {
    var subCategories : [SubCatBody]?
    var pageSize, currentPage, totalPages: Int?
}
// MARK: - Body
struct SubCatBody: Codable {
    var id, isApproved, status, isVeg: Int?
    var taxCategoryID, vendorID, categoryID, subCategoryID: Int?
    var quantity: Int?
    var name, description, otherDescription,shippingtype: String?
    var image: String?
    var barcode, barcodeImage, sku, taxcategory: String?
    var skuImage, brandName, model: String?
    var productType, provisionRate, provision: Int?
    var mrp, minimumSellingPrice, productguarantee, productcategories: String?
    var specificationvalue, categoryspecification, productoptions, addproductoptions: String?
    var shipprofile, title: String?
    var productcondition: String?
    var isFav : Int?
    //isavailablecod,
    var deliverytype, country, tag,VolumeDiscount: String?
    var percentageDiscount: Int?
    var length, width, height,avgRating,specialOffer: String?
    var dimensionsUnit,ratingCount: Int?
    var weight: String?
    var weightUnit, created, updated: Int?
    var createdAt, updatedAt: String?
    var productImages : [ProductImage]?
    
    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg,avgRating,VolumeDiscount,isFav,ratingCount,specialOffer,productImages, shippingtype
        case taxCategoryID = "taxCategoryId"
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case subCategoryID = "subCategoryId"
        case quantity, name, description, otherDescription, image, barcode, barcodeImage, sku, taxcategory, skuImage, brandName, model, productType, provisionRate, provision, mrp, minimumSellingPrice, productguarantee, productcategories, specificationvalue, categoryspecification, productoptions, addproductoptions, shipprofile, title, productcondition,  deliverytype, country, tag, percentageDiscount, length, width, height, dimensionsUnit, weight, weightUnit, created, updated, createdAt, updatedAt
      //  isavailablecod,
    }
}


struct ProductDetailModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ProductDetaiBody?
}

// MARK: - Body
struct ProductDetaiBody: Codable {
    var id, isApproved, status, isVeg: Int?
    var taxCategoryID, vendorID, categoryID, subCategoryID: Int?
    var quantity: Int?
    var name, description, otherDescription, image: String?
    var barcode, barcodeImage, sku, taxcategory: String?
    var skuImage, brandName, model: String?
    var productType, provisionRate, provision: Int?
    var mrp, minimumSellingPrice, productguarantee, productcategories: String?
    var specificationvalue, categoryspecification, productoptions, addproductoptions: String?
    var shipprofile, title, productcondition: String?
    var isavailablecod, shopId: Int?
    var deliverytype, deliverydays, shippingtype, country: String?
    var tag: String?
    var percentageDiscount: Int?
    var length, width, height: String?
    var dimensionsUnit: Int?
    var weight: String?
    var weightUnit, created, updated: Int?
    var createdAt, updatedAt, providerName, providerImage: String?
    var avgRating: String?
    var ratingCount, isFav: Int?
    var productImages: [ProductImage]?
    var productOptions: [ProductOption]?
    
    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg, shopId
        case taxCategoryID = "taxCategoryId"
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case subCategoryID = "subCategoryId"
        case quantity, name, description, otherDescription, image, barcode, barcodeImage, sku, taxcategory, skuImage, brandName, model, productType, provisionRate, provision, mrp, minimumSellingPrice, productguarantee, productcategories, specificationvalue, categoryspecification, productoptions, addproductoptions, shipprofile, title, productcondition, isavailablecod, deliverytype, deliverydays, shippingtype, country, tag, percentageDiscount, length, width, height, dimensionsUnit, weight, weightUnit, created, updated, createdAt, updatedAt, providerName, providerImage, avgRating, ratingCount, isFav, productImages, productOptions
    }
}
// MARK: - ProductOption
struct ProductOption: Codable {
    var id, vendorID, productID: Int?
    var name, color, colorCode, amount: String?
    var size: String?
    var status, created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case vendorID = "vendorId"
        case productID = "productId"
        case name, color, colorCode, amount, size, status, created, updated, createdAt, updatedAt
    }
}
// MARK: - AmountAccColorModel
struct AmountAccColorModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: AmountAccColorBody?
}

// MARK: - AmountAccColorBody
struct AmountAccColorBody: Codable {
    var id, vendorID, productID: Int?
    var name, color, colorCode, amount: String?
    var size: String?
    var status, created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case vendorID = "vendorId"
        case productID = "productId"
        case name, color, colorCode, amount, size, status, created, updated, createdAt, updatedAt
    }
}



// MARK: - SubCategoryModel
struct SearchProductModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [SubCatBody]?
}

