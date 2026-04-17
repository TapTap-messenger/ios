//
//  UserOffersList.swift
//  TapTap
//
//  Created by CQL on 01/08/23.
//

import Foundation
class UserOfferListModel : NSObject
{
    func userOfferListApi(onsuccess: @escaping(([LatestOfferModelBody]?)->())){
        WebService.service(APIs.latestOffer,  service: .get, showHud: true){
            (modeldata: LatestOfferModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
}
