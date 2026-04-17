//
//  OrderCancellationViewModel.swift
//  TapTap
//
//  Created by CQL on 01/09/23.
//

import Foundation
class OrderCancelViewModel: NSObject {
    
    //MARK: - orderCancel
    var cancelCurrentPage = 1
    func orderCancelListApi(dateFrom:Int,dateTo:Int,onsuccess: @escaping(([OrderListingModelBody]?)->()))
    {
        var postParam : parameter = ["limit":100,"page":1]
      
        if dateFrom != 0 || dateTo != 0 {
        postParam = ["dateFrom":dateFrom,"dateTo":dateTo]
        }
        WebService.service(APIs.ordercancellisting,param: postParam, service: .post, showHud: true) {
            (modeldata: OrderListingModel, data, json) in
            onsuccess(modeldata.body?.listing)}
    }
}
