//
//  TaxCatViewModel.swift
//  TapTap
//
//  Created by CQL on 01/08/23.
//

import Foundation
class TaxCatViewModel : NSObject {
    
    //tax category dropDown
    func taxCatApi(onsuccess: @escaping(( [TaxCategoryModelBody]?)->())){
        WebService.service(APIs.taxCategoryListing,  service: .get, showHud: true){
            (modeldata: TaxCategoryModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //Post data
    func taxCategoryadd(productName:String ,productCategoryId:Int,taxCategoryId:Int,taxValue:String, onsuccess: @escaping(()->())) {
        let postParam = [ "productName" :productName,"productCategoryId":productCategoryId,"taxValue":taxValue,"taxCategoryId":taxCategoryId] as [String : Any]
        print(postParam)
        WebService.service(APIs.taxCategoryadd, param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}    }
    
    func taxListApi(onsuccess: @escaping(([TaxListModelBody]?)->())){
        WebService.service(APIs.businessTaxCategoryListing,  service: .post, showHud: true){
            (modeldata: TaxListModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    func deleteTaxApi(taxCategoryId:Int,onsuccess: @escaping(()->())){
        let postParam = [ "taxCategoryId" :taxCategoryId] as [String : Any]
        print(postParam)
        WebService.service(APIs.taxCategorydelete, param: postParam, service: .delete, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
}
