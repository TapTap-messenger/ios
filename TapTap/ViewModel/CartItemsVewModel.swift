//
//  CartItemsVewModel.swift
//  TapTap
//
//  Created by CQL on 18/08/23.
//

import Foundation

class CartItemsViewModel : NSObject {
    
    //CardList
    func cartListingApi(onsuccess: @escaping((CartListingModelBody?)->())){
        WebService.service(APIs.cartItemsListing, service: .get, showHud: true) {
            (modeldata: CartListingModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //AddCardItem
    func addCartItemApi(productId: Int,country: String,qty: Int,color: String,size: String,price: String,onsuccess: @escaping(()->())) {
        let postParam = ["productId": productId,"country": country,"qty": qty,"color": color,"size": size,"price": price] as [String : Any]
        print(postParam)
        WebService.service(APIs.addCartItem, param: postParam, service: .post, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    //updateCartItem
    func updateCartItemApi(qty:Int,id:Int,onsuccess: @escaping(()->())) {
        let postParam = ["qty":qty,"id":id]
        print(postParam)
        WebService.service(APIs.updateCartItem, param: postParam, service: .put, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    //deleteCartItem
    func deleteCartItemApi(id:Int,onsuccess: @escaping(()->())) {
        let postParam = ["id":id] as [String : Any]
        print(postParam)
        WebService.service(APIs.deleteCartItem, param: postParam, service: .delete, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    //placeOrderAPI
    func placeOrderAPI(addressid:Int,amount:Double ,cardId:Int,cvv:Int,deliverySlot:Int ,paymentMode:Int,onsuccess: @escaping(()->())) {
        let postParam = ["addressid":addressid,"amount":amount,"cardId":cardId,"cvv":cvv,"deliverySlot":deliverySlot,"paymentMode":paymentMode] as [String : Any]
        print(postParam)
        WebService.service(APIs.placeorder, param: postParam, service: .post, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    
}
