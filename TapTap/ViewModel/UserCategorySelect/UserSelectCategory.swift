//
//  UserSelectCategory.swift
//  TapTap
//
//  Created by CQL on 01/08/23.
//

import Foundation
class UserSelectCategoryModel : NSObject
{
    //selectCategoryApi
    func selectCategoryApi(categoryId : String,onsuccess: @escaping(([SelectedCategory]?)->())){
        var postParam = parameter()
        if categoryId != "" {
            postParam = ["categoryId" :categoryId ]
        }
       
        WebService.service(APIs.categoryListing, param: postParam ,service: .post, showHud: true) {
            (modeldata: UserCategorylistingModel, data, json) in
            onsuccess(modeldata.body?.reversed())
        }
    }
    //updateCategoryApi
    func updateCategoryApi(categoryId:String,onsuccess: @escaping(()->())){
        let postParam = ["categoryId" :categoryId , "isCategory" : 0,] as [String : Any]
        WebService.service(APIs.updatedHomeSelectedCategory, param: postParam,service: .put, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    func checkSeletCat(onsuccess: @escaping((SelectCatListBody?)->())){
        WebService.service(APIs.getHomeSelectedParentCatgeory,service: .get, showHud: true) {
            (modeldata: SelectCatList, data, json) in
            onsuccess(modeldata.body)}
    }
    func checkSelectCatHome(onsuccess: @escaping((SelectCatListBody?)->())){
        WebService.service(APIs.homeSelectedCategory,service: .get, showHud: true) {
            (modeldata: SelectCatList, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: Get shipping Countries
    func shippingCountriesListAPI(onSuccess: @escaping (([ShippingCountryModelBody]?)->())) {
        WebService.service(.getshippingcountry,service: .get) { (resp: ShippingCountryModel, data, json) in
            onSuccess(resp.body)
        }
    }
    
}
