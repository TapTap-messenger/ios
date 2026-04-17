//
//  UserTopSellerTopListingViewModel.swift
//  TapTap
//
//  Created by CQL on 01/08/23.
//

import Foundation
class TopUserTopSeller : NSObject {
    
    
    
    //MARK: - GET TOP USER
    func getTopUserList(onsuccess: @escaping(([TopUserListingBody]?)->())){
        WebService.service(APIs.TopUsersListing,  service: .get, showHud: true){
            (modeldata: TopUserListing, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    
    //MARK: - GET TOP SELLER
    func getTopSellerList(onsuccess: @escaping(([TopSellerListingBody]?)->())){
        WebService.service(APIs.TopSellersListing,  service: .get, showHud: true){
            (modeldata: TopSellerListing, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - GET TOTAL USER
    func getTotalUserListApi(onsuccess: @escaping(([TotalUserListModelBody]?)->())){
        WebService.service(APIs.getUserList,  service: .get, showHud: true){
            (modeldata: TotalUserListModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - DELIVERY OPTION
    func deliveryOptionListApi(country:String,vendorId:Int,onsuccess: @escaping(([DeliveryOptionModelBody]?)->())){
        let postParam = ["country":country,"vendorId":vendorId] as [String : Any]
        print(postParam)
        WebService.service(APIs.deliveryOptionList, param: postParam ,service: .post, showHud: true){
            (modeldata: DeliveryOptionModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
}
