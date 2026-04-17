//
//  ShippingProfileViewModel.swift
//  TapTap
//
//  Created by CQL on 18/08/23.
//

import Foundation
class ShippingProfileViewModel : NSObject {
    
    //Add profile Shipping
    func addShippingProfileWithmax_weightApi(isEdit:Bool,id:Int,fname:String,zone:String,country:String ,countryCode:Int ,state:String,rate_name:String,cost:String,min_weight:String,max_weight:String,deliveryOption:String, onsuccess: @escaping(()->())) {
        
        if fname.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyProfileName.rawValue, comment: ""))
        }else if zone.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter zone", comment: ""))
        }else if country.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select country", comment: ""))
        }else if state.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select region", comment: ""))
        }else if rate_name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter rate name", comment: ""))
        }else if deliveryOption.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter delivery option", comment: ""))
        }else if cost.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter cost", comment: ""))
        }else if min_weight.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter min weight", comment: ""))
        }else if max_weight.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter max weight", comment: ""))
        }else {
           
            var postParam : parameter = ["fname":fname,"zone":zone,"country":country,"state":state,"countryCode":countryCode,"rate_name":rate_name,"cost":cost,"min_weight":min_weight,"max_weight":max_weight,"deliveryOption":deliveryOption,"min_price":"","max_price":""]
            if isEdit {
                postParam["id"] = id
            }
            
            print(postParam)
            WebService.service(APIs.shippingprofile, param: postParam, service: isEdit == true ? .put : .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        }

        
    }
    
    func addShippingProfileWithmax_priceApi(isEdit:Bool,id:Int,fname:String,zone:String,country:String ,countryCode:Int ,state:String,rate_name:String,cost:String,min_price:String,max_price:String,deliveryOption:String, onsuccess: @escaping(()->())) {
        
        if fname.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: RegexMessage.emptyProfileName.rawValue)
        }else if zone.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter zone", comment: ""))
        }else if country.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select country", comment: ""))
        }else if state.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select region", comment: ""))
        }else if rate_name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter rate name", comment: ""))
        }else if deliveryOption.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter delivery option", comment: ""))
        }else if cost.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter cost", comment: ""))
        }else if min_price.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter min price", comment: ""))
        }else if max_price.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter max price", comment: ""))
        }else {
            var postParam = parameter()
            postParam =  ["fname":fname,"zone":zone,"country":country,"state":state,"countryCode":countryCode,"rate_name":rate_name,"cost":cost,"min_price":min_price,"max_price":max_price,"deliveryOption":deliveryOption,"min_weight":"","max_weight":""]
            
            if isEdit {
                postParam["id"] = id
            }
            
            print(postParam)
            WebService.service(APIs.shippingprofile, param: postParam, service: isEdit == true ? .put : .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        }
        
        
        
    }
    
    func getShippingProfileApi(onsuccess: @escaping(([GetShippingProfileModelBody]?)->())) {
        WebService.service(APIs.shippingprofile, service: .get, showHud: true) {
            (modeldata: GetShippingProfileModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: Delete shipping profile
    func deleteShippingProfileApi(id:Int,onsuccess: @escaping(()->())) {
        let params = ["id":id]
        WebService.service(APIs.shippingprofile,param: params, service: .delete, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
}
