
// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let productDetailsModel = try? JSONDecoder().decode(ProductDetailsModel.self, from: jsonData)

import Foundation

// MARK: - ProductDetailsModel
struct ProductDetailsModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: ProductDetailsModelBody?
}

// MARK: - Body
struct ProductDetailsModelBody: Codable {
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
    var weight : String?
    var vaporianaPoint : Double?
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
    var address: ProductDetailsAddress?
    var shopID, netamount: Int?
    var reviews: [String]?
    var productReviews: [ProductDetailsProductReview]?
    var productImages : [ProductImage]?
    
    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg, productImages, vaporianaPoint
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
        case categoryName, subCategoryName, cartQty, avgRating, address
        case shopID = "shopId"
        case netamount, reviews, productReviews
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
        if let value = try container.decodeIfPresent(String.self, forKey: .volumeDiscount) {
            self.volumeDiscount = value
        } else  if let value = try container.decodeIfPresent(Int.self, forKey: .volumeDiscount) {
            self.volumeDiscount = String(value)
        }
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
        self.address = try container.decodeIfPresent(ProductDetailsAddress.self, forKey: .address)
        self.shopID = try container.decodeIfPresent(Int.self, forKey: .shopID)
        
        if let intValue = try? container.decode(Int.self, forKey: .netamount) {
            self.netamount = intValue
        } else if let stringValue = try? container.decode(String.self, forKey: .netamount),
                  let intValue = Int(stringValue) {
                  self.netamount = intValue
        }
        else {
                  self.netamount = nil
              }
        
        self.reviews = try container.decodeIfPresent([String].self, forKey: .reviews)
        self.productImages = try container.decodeIfPresent([ProductImage].self, forKey: .productImages)
        self.productReviews = try container.decodeIfPresent([ProductDetailsProductReview].self, forKey: .productReviews)
        self.vaporianaPoint = try container.decodeIfPresent(Double.self, forKey: .vaporianaPoint)
    }
}

// MARK: - Address
struct ProductDetailsAddress: Codable {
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

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "userId"
        case name, phone, country, region, postCode, returnPeriod, cancellationPeriod, deliveryType, language, street, town, contact, description
        case firstName = "first_name"
        case lastName = "last_name"
        case phoneNumber = "phone_number"
        case isReturn
        case shopNumber = "shop_number"
        case shopAddress = "shop_address"
        case state, city, zipCode, country2, bannerImage, logo, createdAt, updatedAt
    }
    init(id: Int? = nil, userID: Int? = nil, name: String? = nil, phone: String? = nil, country: String? = nil, region: String? = nil, postCode: String? = nil, returnPeriod: String? = nil, cancellationPeriod: String? = nil, deliveryType: Int? = nil, language: String? = nil, street: String? = nil, town: String? = nil, contact: String? = nil, description: String? = nil, firstName: String? = nil, lastName: String? = nil, phoneNumber: String? = nil, isReturn: Int? = nil, shopNumber: String? = nil, shopAddress: String? = nil, state: String? = nil, city: String? = nil, zipCode: String? = nil, country2: String? = nil, bannerImage: String? = nil, logo: String? = nil, createdAt: String? = nil, updatedAt: String? = nil) {
        self.id = id
        self.userID = userID
        self.name = name
        self.phone = phone
        self.country = country
        self.region = region
        self.postCode = postCode
        self.returnPeriod = returnPeriod
        self.cancellationPeriod = cancellationPeriod
        self.deliveryType = deliveryType
        self.language = language
        self.street = street
        self.town = town
        self.contact = contact
        self.description = description
        self.firstName = firstName
        self.lastName = lastName
        self.phoneNumber = phoneNumber
        self.isReturn = isReturn
        self.shopNumber = shopNumber
        self.shopAddress = shopAddress
        self.state = state
        self.city = city
        self.zipCode = zipCode
        self.country2 = country2
        self.bannerImage = bannerImage
        self.logo = logo
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - ProductReview
struct ProductDetailsProductReview: Codable {
    var review: String?
    var rating: Int?
    var userDetail: ProductDetailsUserDetail?
}

// MARK: - UserDetail
struct ProductDetailsUserDetail: Codable {
    var userID: Int?
    var name, image: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case name, image
    }
    init(userID: Int? = nil, name: String? = nil, image: String? = nil) {
        self.userID = userID
        self.name = name
        self.image = image
    }
}
