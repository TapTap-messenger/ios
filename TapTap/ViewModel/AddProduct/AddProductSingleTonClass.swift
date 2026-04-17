//
//  AddProductSingleTonClass.swift
//  TapTap
//
//  Created by CQL on 19/08/23.
//
import Foundation
import UIKit

class AddProductSingleTon {
     static var shared = AddProductSingleTon()
    
    var name: String?
    var productcategories: String?
    var productSubCategories: String?
    var productSubCategoriesId: Int?
    var productCategoriesId: Int?
    var brandName: String?
    var taxcategory: String?
    var mrp: String?
    var description: String?
    var productguarantee: String?
    var specificationvalue: String?
    var categoryspecification: String?
    var productoptions: String?
    var tag: String?
    var addproductoptions: String?
    var shipprofile: String?
    var weightUnit: String?
    var weight: String?
    var country: String?
    var title: String?
    var quantity: String?
    var productcondition: String?
    var isavailablecod: Int?
    var deliverytype: Int?
    var image: UIImage?
    var multiImages: [ProductMediaModel]?
    var model: String?
    var productType: Int?
    var productTypeName: String?
    var provision: String?
    var provisionRate: String?
    var email: String?
    var phone_number: String?
    var password: String?
    var jobs: String?
    var country_code: String?
    var latitude: Double?
    var longitude: Double?
    var location: String?
    var job_id: String?
    var about: String?
    var branch: String?
    var post_code: String?
    var userCountry: String?
    var userImage: String?
    var deliveryType: String?
    var initialComplete : Bool? = false
    var attributeComplete : Bool? = false
    var shipComplete : Bool? = false
    var mediaComplete : Bool? = false
    var durationComplete : Bool? = false
    var newProductId : Int?
    var deliveryDays : String?
    var shippingType: String?
    var shippingCountries: String?
    
    func reset() {
         deliveryDays = nil
         shippingType = nil
         shippingCountries = nil
         multiImages = nil
         newProductId = nil
         initialComplete  = false
         attributeComplete  = false
         shipComplete  = false
         mediaComplete  = false
         durationComplete  = false
         productSubCategoriesId = nil
         deliveryType = nil
         name = nil
         productcategories = nil
         productSubCategories = nil
         brandName = nil
         taxcategory = nil
         mrp = nil
         description = nil
         productguarantee = nil
         specificationvalue = nil
         categoryspecification = nil
         productoptions = nil
         tag = nil
         addproductoptions = nil
         shipprofile = nil
         weightUnit = nil
         weight = nil
         country = nil
         title = nil
         quantity = nil
         productcondition = nil
         isavailablecod = nil
         deliverytype = nil
         image = nil
         model = nil
         productType = nil
         productTypeName = nil
         provision = nil
         provisionRate = nil
         email = nil
         phone_number = nil
         password = nil
         jobs = nil
         country_code = nil
         latitude = nil
         longitude = nil
         location = nil
         job_id = nil
         about = nil
         branch = nil
         post_code = nil
         userCountry = nil
         userImage = nil
     }
    
}
