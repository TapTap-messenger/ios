// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let getProductListingViewModel = try? JSONDecoder().decode(GetProductListingViewModel.self, from: jsonData)

import Foundation

// MARK: - GetProductListingViewModel
struct GetProductListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [GetProductListingModelBody]?
}

// MARK: - Body
struct GetProductListingModelBody: Codable {
    var id, isApproved, status, isVeg: Int?
    var taxCategoryID, vendorID, categoryID, subCategoryID: Int?
    var quantity: Int?
    var name, description, otherDescription: String?
    var image: String?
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
    var commanDate: Int?
    var netamount :Double?
    var productImages: [ProductImage]?
    
    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg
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
        case categoryName, subCategoryName, cartQty, avgRating, netamount, commanDate,productImages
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
        //  self.volumeDiscount = try container.decodeIfPresent(String.self, forKey: .volumeDiscount)
        if let value = try container.decodeIfPresent(String.self, forKey: .volumeDiscount) {
            self.volumeDiscount = value
        } else  if let value = try container.decodeIfPresent(Int.self, forKey: .volumeDiscount) {
            self.volumeDiscount = String(value)
        }
        self.volumeDiscountCreated = try container.decodeIfPresent(Int.self, forKey: .volumeDiscountCreated)
        self.volumeDiscountQuantity = try container.decodeIfPresent(String.self, forKey: .volumeDiscountQuantity)
        //        self.specialOffer = try container.decodeIfPresent(String.self, forKey: .specialOffer)
        if let value = try container.decodeIfPresent(String.self, forKey: .specialOffer) {
            self.specialOffer = value
        } else  if let value = try container.decodeIfPresent(Int.self, forKey: .specialOffer) {
            self.specialOffer = String(value)
        }
        self.specialOfferstartDate = try container.decodeIfPresent(Int.self, forKey: .specialOfferstartDate)
        self.specialOfferCreated = try container.decodeIfPresent(Int.self, forKey: .specialOfferCreated)
        self.specialOfferendDate = try container.decodeIfPresent(Int.self, forKey: .specialOfferendDate)
        self.volumeDiscountendDate = try container.decodeIfPresent(Int.self, forKey: .volumeDiscountendDate)
        self.volumeDiscountstartDate = try container.decodeIfPresent(Int.self, forKey: .volumeDiscountstartDate)
        self.categoryName = try container.decodeIfPresent(String.self, forKey: .categoryName)
        self.subCategoryName = try container.decodeIfPresent(String.self, forKey: .subCategoryName)
        self.cartQty = try container.decodeIfPresent(Int.self, forKey: .cartQty)
        self.avgRating = try container.decodeIfPresent(String.self, forKey: .avgRating)
        self.netamount = try container.decodeIfPresent(Double.self, forKey: .netamount)
        self.commanDate = try container.decodeIfPresent(Int.self, forKey: .commanDate)
        self.productImages = try container.decodeIfPresent([ProductImage].self, forKey: .productImages)
    }
}

// MARK: - ProductImage
struct ProductImage: Codable {
    var id, productID: Int?
    var image: String?
    var created, updated: Int?
    var createdAt, updatedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case productID = "productId"
        case image, created, updated, createdAt, updatedAt
    }
}


// MARK: - ShareEarnModel
struct ShareEarnModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [ShareEarnBody]?
}

// MARK: - Body
struct ShareEarnBody: Codable {
    var id, isApproved, status, isVeg: Int?
    var taxCategoryID, vendorID, categoryID, subCategoryID: Int?
    var quantity: Int?
    var name, description, otherDescription, image: String?
    var barcode, barcodeImage, sku, taxcategory: String?
    var skuImage, brandName, model: String?
    var productType, provisionRate, provision: Int?
    var mrp, minimumSellingPrice, productguarantee: String?
    var productcategories: String?
    var specificationvalue, categoryspecification, productoptions, addproductoptions: String?
    var shipprofile, title: String?
    var productcondition: String?
    var isavailablecod: Int?
    var deliverytype: String?
    var deliverydays, shippingtype: String?
    var country, tag: String?
    var percentageDiscount: Int?
    var length, width, height: String?
    var dimensionsUnit: Int?
    var weight: String?
    var weightUnit, created, updated: Int?
    var createdAt, updatedAt, avgRating: String?
    var ratingCount: Int?
    var productImages: [ProductImage]?
    
    enum CodingKeys: String, CodingKey {
        case id, isApproved, status, isVeg, ratingCount
        case taxCategoryID = "taxCategoryId"
        case vendorID = "vendorId"
        case categoryID = "categoryId"
        case subCategoryID = "subCategoryId"
        case quantity, name, description, otherDescription, image, barcode, barcodeImage, sku, taxcategory, skuImage, brandName, model, productType, provisionRate, provision, mrp, minimumSellingPrice, productguarantee, productcategories, specificationvalue, categoryspecification, productoptions, addproductoptions, shipprofile, title, productcondition, isavailablecod, deliverytype, deliverydays, shippingtype, country, tag, percentageDiscount, length, width, height, dimensionsUnit, weight, weightUnit, created, updated, createdAt, updatedAt, avgRating, productImages
    }
    
    init(from decoder: Decoder) throws {
        
        do {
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
            self.ratingCount = try container.decodeIfPresent(Int.self, forKey: .ratingCount)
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
            self.deliverydays = try container.decodeIfPresent(String.self, forKey: .deliverydays)
            self.shippingtype = try container.decodeIfPresent(String.self, forKey: .shippingtype)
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
            self.avgRating = try container.decodeIfPresent(String.self, forKey: .avgRating)
            self.productImages = try container.decodeIfPresent([ProductImage].self, forKey: .productImages)
        } catch {
            print("shareEarn model error is ----",error.localizedDescription)
        }
        
        
    }
    
}
