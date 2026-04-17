//
//  VolumeDisscountViewModel.swift
//  TapTap
//
//  Created by CQL on 18/08/23.
//

import Foundation
class VolumeDisscountViewModel : NSObject {
    //list
    func getVolumeDiscountListingApi(dateFrom:Int, dateTo:Int,onsuccess: @escaping(([VolumeDiscountListingModelBody]?)->())) {
        
        var params = parameter()
        if dateFrom != 0 || dateTo != 0{
            params = ["startDate":dateFrom,"endDate":dateTo]
        }
        
        
        WebService.service(APIs.volumeDiscountListing,param: params, service: .post, showHud: true) {
            (modeldata: VolumeDiscountListingModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //AddVolume
    func addVolumeDiscountApi(startDate:Int,endDate:Int,onsuccess: @escaping(()->())) {
        let postParam = ["startDate" :startDate,"endDate":endDate] 
        WebService.service(APIs.volumeDiscount, param: postParam,service: .post, showHud: true) {
            (modeldata: HomeListModel, data, json) in
            onsuccess()
        }
    }
    
    
    //MARK: Delete volume discount
    func deleteVolDiscount(id:Int,onsuccess: @escaping(()->())){
        let postParam = ["id":id]
        WebService.service(APIs.volumeDiscount, param: postParam,service: .delete, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
}
