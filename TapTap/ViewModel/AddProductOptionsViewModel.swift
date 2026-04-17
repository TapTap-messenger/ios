//
//  AddProductOptionsViewModel.swift
//  TapTap
//
//  Created by CQL on 12/10/23.
//

import Foundation

class AddProductOptionViewModel : NSObject {
    
    func addProductOption(name:String,color:String,colorCode : String ,size:String,productId:Int,amount:String,onsuccess: @escaping(()->())){
        if CheckValidation.validateProductOption(name: name, color: color, size: size) {
            let postParam = ["name":name,"color":color,"colorCode":colorCode,"size":size,"productId":productId,"amount": amount] as [String : Any]
            print(postParam)
            WebService.service(APIs.addproductoptions,param: postParam,service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()}
        }
        
        
    }
    
    func optionProductList(onsuccess: @escaping((ProductOptionsListingModelBody?)->())){
        WebService.service(APIs.productoptionslisting,service: .post, showHud: true) {
            (modeldata: ProductOptionsListingModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    
    func productTagsListingApi(tag:String,onsuccess: @escaping(([TagSearchBody]?)->())){
        let params = ["tag":tag]
        WebService.service(APIs.producttagslisting,param: params,service: .get, showHud: true) {
            (modeldata: TagSearchModel, data, json) in
            onsuccess(modeldata.body)}
    }
}
