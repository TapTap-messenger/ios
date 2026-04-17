//
//  AtmCardViewModel.swift
//  TapTap
//
//  Created by CQL on 28/08/23.
//

import Foundation
class AtmCardViewModel : NSObject
{
    
    //MARK: - CARD LIST
    func cardListApi(onsuccess: @escaping((ATMCardListModelBody?)->())){
        WebService.service(APIs.allCards,  service: .get, showHud: true){
            (modeldata: ATMCardListModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - ADD CARD
    func addCardApi(cardType:String,name:String,cardNumber:String,month:String,year:String,onsuccess: @escaping(()->())){
        let postParam = ["cardType" :cardType,"name":name,"cardNumber":cardNumber,"month":month,"year":year] as [String : Any]
        print(postParam)
        WebService.service(APIs.addCard,param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    func addNewCardApi(cardType:String,name:String,cardNumber:String,Expiry:String,onsuccess: @escaping(()->())){
        let expiry = Expiry.components(separatedBy: "-")
       // Expiry.split(separator: "-")
        let numberFormatter = NumberFormatter()
        let month = numberFormatter.number(from: expiry[0])?.intValue ?? 0
        let formattedMonth = String(format: "%02d", month)
        let year = Int(expiry[1] ) ?? 0
        let postParam = ["cardType" :cardType,"name":name,"cardNumber":cardNumber,"month":formattedMonth,"year":year] as [String : Any]
        print(postParam)
        WebService.service(APIs.addCard,param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    
    //MARK: - Delete CARD
    func deleteCardAPI(id:Int,onsuccess: @escaping(()->())){
        let params = ["id":id]
        WebService.service(APIs.deleteCard,param: params, service: .delete, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: - REMOVE CARD
    func removeAllCard(onsuccess: @escaping(()->())){
        WebService.service(APIs.emptyCart, service: .delete, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    
    
    
}
