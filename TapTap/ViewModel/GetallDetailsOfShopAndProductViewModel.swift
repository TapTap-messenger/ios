//
//  GetallDetailsOfShopAndProductViewModel.swift
//  TapTap
//
//  Created by CQL on 19/09/23.
//

import Foundation

class GetallShopDetailsAndProductViewModel : NSObject {
    
    // MARK: Get Shop Delails API
    func getShopDelail(vendorId:Int,onsuccess: @escaping((ShopDetailModelBody?)->())) {
        let postParam = ["vendorId":vendorId] as [String : Any]
        print(postParam)
        WebService.service(APIs.shopDetail,param: postParam,service: .post, showHud: true) {
            (modeldata: ShopDetailModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    // MARK: Get Shop Rating API
    func getShopRating(shopId:Int,onsuccess: @escaping((ShopRatingBody?)->())){
        let postParam = ["shopId":shopId]
        print(postParam)
        WebService.service(APIs.getShopRating,param: postParam,service: .post, showHud: true) {
            (modeldata: ShopRatingReviewModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    // MARK: Get shop product API
    func getShopProductAPI(categoryId: Int,vendorId: Int,onSuccess: @escaping (([ProductDetaiBody]?)->())){
        let params = ["categoryId": categoryId,"vendorId": vendorId]
        WebService.service(.businessProductListing,param: params,service: .post) { (resp:ShopProdcutsModel, data, json) in
            onSuccess(resp.body)
        }
    }
    
    
}
