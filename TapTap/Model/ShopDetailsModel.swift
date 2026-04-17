// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let shopDetailModel = try? JSONDecoder().decode(ShopDetailModel.self, from: jsonData)

import Foundation

// MARK: - ShopDetailModel
struct ShopDetailModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body:ShopDetailModelBody?
}

// MARK: - Body
struct ShopDetailModelBody: Codable {
    var count, shopRated: Int?
    var shopDetail: ShopDetail?
    var product: [Product1]?
}
// MARK: - Product
struct Product1: Codable {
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
    var categoryName, subCategoryName: String?
    var cartQty: Int?
    var avgRating: String?
    var netamount, commanDate: Int?
    var productImages: [ProductImage]?
    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg, productImages
        case taxCategoryID = "taxCategoryId"
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case subCategoryID = "subCategoryId"
        case quantity, name, description, otherDescription, image, barcode, barcodeImage, sku, taxcategory, skuImage, brandName, model, productType, provisionRate, provision, mrp, minimumSellingPrice, productguarantee, productcategories, specificationvalue, categoryspecification, productoptions, addproductoptions, shipprofile, title, productcondition, isavailablecod, deliverytype, country, tag, percentageDiscount, length, width, height, dimensionsUnit, weight, weightUnit, created, updated, createdAt, updatedAt, sellerName, isFav, favCount
        case volumeDiscount = "VolumeDiscount"
        case volumeDiscountCreated = "VolumeDiscountCreated"
        case volumeDiscountQuantity = "VolumeDiscountQuantity"
        case specialOffer, specialOfferstartDate, specialOfferCreated, specialOfferendDate
        case volumeDiscountendDate = "VolumeDiscountendDate"
        case volumeDiscountstartDate = "VolumeDiscountstartDate"
        case categoryName, subCategoryName, cartQty, avgRating, netamount, commanDate
    }
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(Int.self, forKey: .id)
        self.isApproved = try container.decodeIfPresent(Int.self, forKey: .isApproved)
        self.status = try container.decodeIfPresent(Int.self, forKey: .status)
        self.isVeg = try container.decodeIfPresent(Int.self, forKey: .isVeg)
        self.taxCategoryID = try container.decodeIfPresent(Int.self, forKey: .taxCategoryID)
        self.vendorID = try container.decodeIfPresent(Int.self, forKey: .vendorID)
        self.categoryID = try container.decodeIfPresent(Int.self, forKey: .categoryID)
        self.subCategoryID = try container.decodeIfPresent(Int.self, forKey: .subCategoryID)
        self.quantity = try container.decodeIfPresent(Int.self, forKey: .quantity)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.otherDescription = try container.decodeIfPresent(String.self, forKey: .otherDescription)
        self.image = try container.decodeIfPresent(String.self, forKey: .image)
        self.barcode = try container.decodeIfPresent(String.self, forKey: .barcode)
        self.barcodeImage = try container.decodeIfPresent(String.self, forKey: .barcodeImage)
        self.sku = try container.decodeIfPresent(String.self, forKey: .sku)
        self.taxcategory = try container.decodeIfPresent(String.self, forKey: .taxcategory)
        self.skuImage = try container.decodeIfPresent(String.self, forKey: .skuImage)
        self.brandName = try container.decodeIfPresent(String.self, forKey: .brandName)
        self.model = try container.decodeIfPresent(String.self, forKey: .model)
        self.productType = try container.decodeIfPresent(Int.self, forKey: .productType)
        self.provisionRate = try container.decodeIfPresent(Int.self, forKey: .provisionRate)
        self.provision = try container.decodeIfPresent(Int.self, forKey: .provision)
        self.mrp = try container.decodeIfPresent(String.self, forKey: .mrp)
        self.minimumSellingPrice = try container.decodeIfPresent(String.self, forKey: .minimumSellingPrice)
        self.productguarantee = try container.decodeIfPresent(String.self, forKey: .productguarantee)
        self.productcategories = try container.decodeIfPresent(String.self, forKey: .productcategories)
        self.specificationvalue = try container.decodeIfPresent(String.self, forKey: .specificationvalue)
        self.categoryspecification = try container.decodeIfPresent(String.self, forKey: .categoryspecification)
        self.productoptions = try container.decodeIfPresent(String.self, forKey: .productoptions)
        self.addproductoptions = try container.decodeIfPresent(String.self, forKey: .addproductoptions)
        self.shipprofile = try container.decodeIfPresent(String.self, forKey: .shipprofile)
        self.title = try container.decodeIfPresent(String.self, forKey: .title)
        self.productcondition = try container.decodeIfPresent(String.self, forKey: .productcondition)
        self.isavailablecod = try container.decodeIfPresent(Int.self, forKey: .isavailablecod)
        self.deliverytype = try container.decodeIfPresent(String.self, forKey: .deliverytype)
        self.country = try container.decodeIfPresent(String.self, forKey: .country)
        self.tag = try container.decodeIfPresent(String.self, forKey: .tag)
        self.percentageDiscount = try container.decodeIfPresent(Int.self, forKey: .percentageDiscount)
        self.length = try container.decodeIfPresent(String.self, forKey: .length)
        self.width = try container.decodeIfPresent(String.self, forKey: .width)
        self.height = try container.decodeIfPresent(String.self, forKey: .height)
        self.dimensionsUnit = try container.decodeIfPresent(Int.self, forKey: .dimensionsUnit)
        self.weight = try container.decodeIfPresent(String.self, forKey: .weight)
        self.weightUnit = try container.decodeIfPresent(Int.self, forKey: .weightUnit)
        self.created = try container.decodeIfPresent(Int.self, forKey: .created)
        self.updated = try container.decodeIfPresent(Int.self, forKey: .updated)
        self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        self.updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt)
        self.sellerName = try container.decodeIfPresent(String.self, forKey: .sellerName)
        self.isFav = try container.decodeIfPresent(Int.self, forKey: .isFav)
        self.favCount = try container.decodeIfPresent(Int.self, forKey: .favCount)
        self.volumeDiscount = try container.decodeIfPresent(String.self, forKey: .volumeDiscount)
        self.volumeDiscountCreated = try container.decodeIfPresent(Int.self, forKey: .volumeDiscountCreated)
        self.volumeDiscountQuantity = try container.decodeIfPresent(String.self, forKey: .volumeDiscountQuantity)
        self.specialOffer = try container.decodeIfPresent(String.self, forKey: .specialOffer)
        self.specialOfferstartDate = try container.decodeIfPresent(Int.self, forKey: .specialOfferstartDate)
        self.specialOfferCreated = try container.decodeIfPresent(Int.self, forKey: .specialOfferCreated)
        self.specialOfferendDate = try container.decodeIfPresent(Int.self, forKey: .specialOfferendDate)
        self.volumeDiscountendDate = try container.decodeIfPresent(Int.self, forKey: .volumeDiscountendDate)
        self.volumeDiscountstartDate = try container.decodeIfPresent(Int.self, forKey: .volumeDiscountstartDate)
        self.categoryName = try container.decodeIfPresent(String.self, forKey: .categoryName)
        self.subCategoryName = try container.decodeIfPresent(String.self, forKey: .subCategoryName)
        self.cartQty = try container.decodeIfPresent(Int.self, forKey: .cartQty)
        self.avgRating = try container.decodeIfPresent(String.self, forKey: .avgRating)
        self.productImages = try container.decodeIfPresent([ProductImage].self, forKey: .productImages)
        if let intValue = try? container.decode(Int.self, forKey: .netamount) {
            self.netamount = intValue
        } else if let stringValue = try? container.decode(String.self, forKey: .netamount),
                  let intValue = Int(stringValue) {
            self.netamount = intValue
        } else {
            self.netamount = nil
        }
        //        self.netamount = try container.decodeIfPresent(Int.self, forKey: .netamount)
        self.commanDate = try container.decodeIfPresent(Int.self, forKey: .commanDate)
    }
}

// MARK: - ShopDetail
struct ShopDetail: Codable {
    var id, userID: Int?
    var name, phone, country, region: String?
    var postCode, returnPeriod, cancellationPeriod: String?
    var deliveryType: Int?
    var language, street, town, contact: String?
    var description, firstName, lastName, phoneNumber: String?
    var isReturn: Int?
    var shopNumber, shopAddress, state, city: String?
    var zipCode, country2, bannerImage, logo: String?
    var createdAt, updatedAt: String?
    var isRating, isFav: Int?
    var avgRating: Double?
    var userImage, email, shopLink: String?
    var friendshipStatus: Int?
    
    enum CodingKeys: String, CodingKey {
        case id, friendshipStatus, contact, description, email, shopLink
        case userID = "userId"
        case name, phone, country, region, postCode, returnPeriod, cancellationPeriod, deliveryType, language, street, town
        case firstName = "first_name"
        case lastName = "last_name"
        case phoneNumber = "phone_number"
        case isReturn
        case shopNumber = "shop_number"
        case shopAddress = "shop_address"
        case state, city, zipCode, country2, bannerImage, logo, createdAt, updatedAt, avgRating, isRating, isFav, userImage
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(Int.self, forKey: .id)
        self.userID = try container.decodeIfPresent(Int.self, forKey: .userID)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.phone = try container.decodeIfPresent(String.self, forKey: .phone)
        self.country = try container.decodeIfPresent(String.self, forKey: .country)
        self.region = try container.decodeIfPresent(String.self, forKey: .region)
        self.postCode = try container.decodeIfPresent(String.self, forKey: .postCode)
        self.returnPeriod = try container.decodeIfPresent(String.self, forKey: .returnPeriod)
        self.cancellationPeriod = try container.decodeIfPresent(String.self, forKey: .cancellationPeriod)
        self.deliveryType = try container.decodeIfPresent(Int.self, forKey: .deliveryType)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.street = try container.decodeIfPresent(String.self, forKey: .street)
        self.town = try container.decodeIfPresent(String.self, forKey: .town)
        self.contact = try container.decodeIfPresent(String.self, forKey: .contact)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.firstName = try container.decodeIfPresent(String.self, forKey: .firstName)
        self.friendshipStatus = try container.decodeIfPresent(Int.self, forKey: .friendshipStatus)
        self.lastName = try container.decodeIfPresent(String.self, forKey: .lastName)
        self.phoneNumber = try container.decodeIfPresent(String.self, forKey: .phoneNumber)
        self.isReturn = try container.decodeIfPresent(Int.self, forKey: .isReturn)
        self.shopNumber = try container.decodeIfPresent(String.self, forKey: .shopNumber)
        self.shopAddress = try container.decodeIfPresent(String.self, forKey: .shopAddress)
        self.state = try container.decodeIfPresent(String.self, forKey: .state)
        self.city = try container.decodeIfPresent(String.self, forKey: .city)
        self.zipCode = try container.decodeIfPresent(String.self, forKey: .zipCode)
        self.country2 = try container.decodeIfPresent(String.self, forKey: .country2)
        self.bannerImage = try container.decodeIfPresent(String.self, forKey: .bannerImage)
        self.logo = try container.decodeIfPresent(String.self, forKey: .logo)
        self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        self.updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt)
        self.avgRating = try container.decodeIfPresent(Double.self, forKey: .avgRating)
        self.isRating = try container.decodeIfPresent(Int.self, forKey: .isRating)
        self.isFav = try container.decodeIfPresent(Int.self, forKey: .isFav)
        self.userImage = try container.decodeIfPresent(String.self, forKey: .userImage)
        self.email = try container.decodeIfPresent(String.self, forKey: .email)
        self.shopLink = try container.decodeIfPresent(String.self, forKey: .shopLink)
    }
    
}
// MARK: - ShopRatingModel
struct ShopRatingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [String: Int]?
}
