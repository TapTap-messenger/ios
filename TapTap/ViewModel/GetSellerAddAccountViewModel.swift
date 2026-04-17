//
//  GetSellerAddAccountViewModel.swift
//  TapTap
//
//  Created by CQL on 23/08/23.
//

import Foundation

class GetSellerAddAcountViewModel : NSObject {
    
    //MARK: - GET SELLER ADDED USER
    func getSellerAddAcountApi(onsuccess: @escaping(([GetSellerAccountModelBody]?)->())) {
            WebService.service(APIs.getMyUsers,service: .get, showHud: true) {
            (modeldata: GetSellerAccountModel, data, json) in
                onsuccess(modeldata.body)}
    }
}
