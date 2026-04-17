//
//  GetCountriesViewModel.swift
//  TapTap
//
//  Created by CQL on 19/08/23.
//

import Foundation
class GetCountriesViewModel : NSObject {
    
    //get countries
    func getCountriesApi(zone:String,onsuccess: @escaping(([CountriesModelBody]?)->())) {
        WebService.service(APIs.getCountriesByZone, param: ["zone":zone],service: .get, showHud: true) {
            (modeldata: CountriesModel, data, json) in
            onsuccess(modeldata.body)}
    }
//
//    //getState
//    func getStateApi(country_code:String,onsuccess: @escaping(([GetStateModelBody]?)->())) {
//        let postParam = ["country_code" :country_code] as [String : Any]
//        WebService.service(APIs.states,param: postParam, service: .get, showHud: true) {
//            (modeldata: GetStateModel, data, json) in
//            print(postParam)
//            onsuccess(modeldata.body)}
//    }
    
    //getState
    func getStateApi(country_code:String,onsuccess: @escaping(([CountryStateModelBody]?)->())) {
        WebService.service(APIs.getState,urlAppendId: country_code, service: .get, showHud: true) {
            (modeldata: CountryStateModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
}
