//
//  productOptionsViewModel.swift
//  TapTap
//
//  Created by CQL on 05/09/23.
//

import Foundation
class productOptionsViewModel: NSObject {
    
    //MARK: - orderCancel
    func productOptionsApi(dateFrom:String,dateTo:String,onsuccess: @escaping(([OrderCancellationRequestModelBody]?)->()))
    {
        let postParam = ["dateFrom":dateFrom,"dateTo":dateTo,"limit":50,"page":1] as [String : Any]
        print(postParam)
        WebService.service(APIs.ordercancellisting, service: .post, showHud: true) {
            (modeldata: OrderCancellationRequestModel, data, json) in
            onsuccess(modeldata.body)}
    }
}
