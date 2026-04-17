//
//  ProductDetailsOrListViewModel.swift
//  TapTap
//
//  Created by CQL on 19/08/23.
//

import Foundation
import UIKit

class ProductDetailsOrListViewModel : NSObject {
    
    //MARK: - product details
    func getProductDetailApi(id:Int,onsuccess: @escaping((ProductDetailsModelBody?)->()))  {
        let postParam = ["id" :id] as [String : Any]
        WebService.service(APIs.productDetail,param: postParam, service: .post, showHud: true) {
            (modeldata: ProductDetailsModel, data, json) in
            print(postParam)
            onsuccess(modeldata.body)}
    }
    
    
    //MARK: Add Product tags
    
    func addProductTags(productId:Int,tag:String,addproductoptions:Int,onsuccess: @escaping(()->())){
        let postParam = ["productId" :productId,"tag":tag,"addproductoptions":addproductoptions] as [String : Any]
        WebService.service(.addTagsOptions,param: postParam,service: .post) { (resp:NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: - ADD PRODUCT
    func addProductApi(productId:Int,apiType:Int,name:String,productcategories:String,brandName:String,taxcategory:String,mrp:String,description:String,productguarantee:String,specificationvalue:String,categoryspecification:String,productoptions:String,tag:String,addproductoptions:String,shipprofile:String,weightUnit:String,weight:String,country:String,title:String,quantity:String,productcondition:String,isavailablecod:Int,deliverytype:Int,image:UIImage,multipleImg:[UIImage],model:String,productType:Int,provision:String,provisionRate:String,subCategoryId:Int,categoryId:Int,deliverydays:String,shippingtype:String,shippingCountry:String,onsuccess: @escaping((AddProductBody?)->())) {
       
        var imageInfo = [ImageStructInfo]()
        
        for i in 0..<(multipleImg.count) {
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imgInfo = ImageStructInfo.init(fileName: "Img\(date[i]).jpeg", type: "jpeg", data: multipleImg[i].toData() , key: "image")
            imageInfo.append(imgInfo)
        }
        
        var parmsPost = parameter()
        parmsPost = ["name":name,"productcategories":productcategories,"brandName":brandName,"taxcategory":taxcategory,"mrp":mrp,"description":description,"productguarantee":productguarantee,"specificationvalue":specificationvalue,"categoryspecification":categoryspecification,"productoptions":productoptions,"tag":tag,"addproductoptions":addproductoptions,"shipprofile":shipprofile,"weightUnit":weightUnit,"weight":weight,"country":country,"title":title,"quantity":quantity,"productcondition":productcondition,"isavailablecod":isavailablecod,"deliverytype":deliverytype,"image":imageInfo,"productType":productType,"provision":provision,"provisionRate":provisionRate,"subCategoryId":subCategoryId,"categoryId":categoryId,"model":model,"deliverydays": deliverydays,"shippingtype":shippingtype,"shippingCountry":shippingCountry] as [String :Any]
        if apiType == 2 {
            parmsPost["productId"] = productId
        }
        WebService.service(APIs.product,param: parmsPost, service: apiType == 1 ? .post : .put, showHud: true) {
            (modeldata: AddProductModel, data, json) in
            CommonUtilities.shared.showAlert(message: modeldata.message?.capitalized ?? "")
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: Delete product image api
    func deleteProductImage(imageId:Int, productId:Int,onSuccess: @escaping(()->())){
        let params = ["imageId":imageId,"productId":productId]
        WebService.service(.product,param: params,service: .put) { (resp: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    
    //MARK: MarketPlaceListing API
    func getMarketPlaceListAPI(onSuccess: @escaping((MarketPlaceBody?)->())){
        WebService.service(APIs.marketplaceListing, service: .post, showHud: true) {
            (modeldata: MarketPlaceModel, data, json) in
            onSuccess(modeldata.body)
        }
    }
    
    //MARK: Search Product API
    var searchListBody : [SubCatBody]?
    func searchProductAPI(searchKeywork:String,onSuccess: @escaping(()->())) {
        WebService.service(APIs.marketplaceListing,param: ["searchKeywork":searchKeywork], service: .post, showHud: false) {
            (modeldata: SearchProductModel, data, json) in
            self.searchListBody = modeldata.body
            onSuccess()
        }
    }
    
    //MARK: SubCatListing API
    var SubCatBody : [SubCatBody]?
    var CategoryBody : [CategoryBody]?
    var SubCatTotalPages = 1
    var SubCatCurrentPage = 1
    func getSubCatListAPI(type:Int,categoryId:Int,subcategoryId:Int,showLoader :Bool = true,pageNumber: Int,totalItemPerPage: Int,isLoading:Bool? = false,onSuccess: @escaping(()->())) {
        var params = parameter()
        if type == 0 { // for fetch subcategory under cat
            params = ["limit":100,"page":1]
            params["categoryId"] = categoryId
        }
        if type == 1 { //  for fetch product under subCat
            params = ["limit":totalItemPerPage,"page":pageNumber]
            params["subcategoryId"] = subcategoryId
        }
        if type == 0 {
            WebService.service(.subCategoryProducts,param: params,service: .post) { (resp:CategoryModel, data, json) in
                self.CategoryBody = resp.body?.categories ?? []
                onSuccess()
            }
        }else {
            WebService.service(.subCategoryProducts,param: params,service: .post,showHud:showLoader) { (resp:SubCategoryModel, data, json) in
                if isLoading == false {
                    self.SubCatBody?.removeAll()
                    self.SubCatCurrentPage = resp.body?.currentPage ?? 0
                    self.SubCatBody = resp.body?.subCategories?.reversed()
                } else {
                    self.SubCatBody?.append(contentsOf: resp.body?.subCategories?.reversed() ?? [])
                }
                onSuccess()
            }
        }
        
    }
    
    
    // MARK: Product detail API
    var productBody : ProductDetaiBody?
    func productDetailAPI(productID : Int,onSuccess: @escaping (()->())) {
        let params = ["id": productID]
        WebService.service(.productDetails,param: params,service: .post) { (resp: ProductDetailModel, data, json) in
            self.productBody = resp.body
            onSuccess()
        }
    }

    // MARK: Product Size&Price API
    var amountAccColorBody : AmountAccColorBody?
    func productSizeAPI(color : String,productId:Int,onSuccess: @escaping (()->())) {
        let params : parameter = ["color": color,"productId":productId]
        WebService.service(.amountAccColor,param: params,service: .post) { (resp: AmountAccColorModel, data, json) in
            self.amountAccColorBody = resp.body
            onSuccess()
        }
    }
    
    
}
