//
//  OrderListingViewModel.swift
//  TapTap
//
//  Created by CQL on 01/09/23.
//

import Foundation
class OrderListingViewModel: NSObject {
    
    //MARK: Return Order API
    func returnorderAPI(orderId:Int,productId:Int,reason:String,netAmount:String,onSuccess:@escaping(()->())){
        let params : parameter = ["orderId": orderId,"productId":productId,"reason":reason,"netAmount":netAmount]
        WebService.service(.returnorder,param: params,service: .post) { (resp: NewCommonModel, data, json )in
            onSuccess()
        }
    }
    
    
    //MARK: Cancel Order API
    func cancelOrderAPI(orderId:Int,productId:Int,reason:String,netAmount:String,onSuccess:@escaping(()->())){
        let params : parameter = ["orderId": orderId,"productId":productId,"reason":reason,"netAmount":netAmount]
        WebService.service(.cancelorder,param: params,service: .post) { (resp: NewCommonModel, data, json )in
            onSuccess()
        }
    }
    
    //MARK: Cancel Order API
    func accRejReturnAPI(id:Int,returnStatus:Int,onSuccess:@escaping(()->())){
        let params : parameter = ["id":id,"returnStatus": returnStatus]
        WebService.service(.acceptReturnOrder,param: params,service: .post) { (resp: NewCommonModel, data, json )in
            onSuccess()
        }
    }
    
    
    //MARK: - orderListing
    var orderTotalPages = 1
    var orderCurrentPage = 1
    func orderListingApi(dateFrom:Int,dateTo:Int,showLoader :Bool = true,pageNumber: Int = 1,totalItemPerPage: Int = 100,isLoading:Bool? = false,onsuccess: @escaping(([OrderListingModelBody]?)->())) {
        var postParam : parameter = ["limit":totalItemPerPage,"page":pageNumber]
        if dateFrom != 0 || dateTo != 0 {
            postParam = ["dateFrom":dateFrom,"dateTo":dateTo]
        }
    
        print(postParam)
        WebService.service(APIs.orderListing,param: postParam, service: .post, showHud: showLoader) {
            (modeldata: OrderListingModel, data, json) in
            self.orderTotalPages = modeldata.body?.totalPages ?? 0
            onsuccess(modeldata.body?.orders)
        }
    }
    
    //MARK: OrderListing by orderId
    func orderListByIdApi(id:Int,onsuccess: @escaping((OrderListBody?)->())){
        let params = ["id":id]
        WebService.service(APIs.orderListing,param: params, service: .post, showHud: true) {
            (modeldata: OrderListModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    
    
//    func orderReturnListingApi(dateFrom:Int,dateTo:Int,onsuccess: @escaping(([OrderreturnlistingBody]?)->())) {
//        var postParam = parameter()
//        if dateFrom != 0 || dateTo != 0 {
//        postParam = ["dateFrom":dateFrom,"dateTo":dateTo]
//        }
//        
//        print(postParam)
//        WebService.service(APIs.orderreturnlisting,param: postParam, service: .post, showHud: true) {
//            (modeldata: OrderreturnlistingModel, data, json) in
//            onsuccess(modeldata.body)}
//    }
    //GAURAV
    func orderReturnListingApi(dateFrom:Int,dateTo:Int,showLoader :Bool = true,pageNumber: Int,totalItemPerPage: Int,isLoading:Bool? = false,onsuccess: @escaping(([OrderListingModelBody]?)->())) {
        
        var postParam = parameter()
        postParam = ["limit":100,"page":1]
        if dateFrom != 0 || dateTo != 0 {
            
        postParam = ["dateFrom":dateFrom,"dateTo":dateTo]
        }
        
        print(postParam)
        WebService.service(APIs.orderreturnlisting,param: postParam, service: .post, showHud: true) {
            (modeldata: OrderListingModel, data, json) in
            onsuccess(modeldata.body?.listing)}
    }
    
    
    //MARK: updateOrderStatus
    // 0=>pending 1=>inProgress 2=>Complete
    func updateOrderStatusAPI(id:Int,orderStatus:Int,deliveryTime:Int,onSuccess: @escaping(()->())){
        var params = parameter()
        params = ["id":id,"orderStatus":orderStatus]
        
        if orderStatus != 0{
            params["deliveryTime"] = deliveryTime
        }
        
        WebService.service(.updateOrderStatus,param: params,service: .put) { (resp:NewCommonModel, data, json )in
            onSuccess()
        }
    }
    
    //MARK: updateReceivedStatus
    func updateReceivedStatusAPI(id:Int,isReceived:Int,onSuccess: @escaping(()->())){
        let postParams = ["id":id,"isReceived":isReceived]
        WebService.service(.updateReceivedStatus,param: postParams,service: .put) { (resp: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    //MARK: Update Escrow timing
    func updateEscrowTiming(orderItemId:Int,escrowTime:Int,onSuccess: @escaping(()->())){
        let postParams = ["orderItemId":orderItemId,"escrowTime":escrowTime]
        WebService.service(.escrow,param: postParams,service: .put) { (resp: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    
    //MARK: Get Escrow timing
    func getEscrowTiming(onSuccess: @escaping(([EscrowListBody]?)->())){
        WebService.service(.escrow,service: .get) { (resp: EscrowListModel, data, json) in
            onSuccess(resp.body)
        }
    }
    
    func addProductReviewAPI(productId:Int,review:String,rating:Int,onSuccess: @escaping(()->())){
        let postParams = ["productId":productId,"review":review,"rating":rating] as [String : Any]
        WebService.service(.addProductReview,param: postParams,service: .post) { (resp: NewCommonModel, data, json) in
            onSuccess()
        }
    }
    
    
}
