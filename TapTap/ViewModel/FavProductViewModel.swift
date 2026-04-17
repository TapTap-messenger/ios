//
//  FavProductViewModel.swift
//  TapTap
//
//  Created by CQL on 17/08/23.
//

import Foundation
class FavProductViewModel : NSObject {
    
    //MARK: - ADD TO FAV
    func addToFavApi(productId:Int ,onsuccess: @escaping(()->())) {
        let postParam = ["productId" :productId] 
        print(postParam)
        WebService.service(APIs.addProductFav, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: - ADD TO SHOP
    func addToFavShop(shopId:Int ,onsuccess: @escaping(()->())) {
        let postParam = ["shopId" :shopId]
        print(postParam)
        WebService.service(APIs.addshopFav, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: - FAV LIST PRODUCT
    func getFavProductListApi(onsuccess: @escaping(([FavouriteProductModelBody]?)->())) {
        WebService.service(APIs.myFavProducts, service: .get, showHud: true) {
            (modeldata: FavouriteProductModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - FAV LIST PRODUCT
    func getFavShopListApi(onsuccess: @escaping(([FavShopModelBody]?)->())) {
        WebService.service(APIs.myFavShops, service: .get, showHud: true) {
            (modeldata:  FavShopModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
}
