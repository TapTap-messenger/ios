//
//  AddAddressViewModel.swift
//  TapTap
//
//  Created by CQL on 28/08/23.
//

import Foundation
import UIKit

class AddAddressViewMidel : NSObject{
    
    //MARK: - ADD CARD
    func addAddressApi(firstname:String,lastname:String,address:String,state:String,city:String,country:String,postalcode:String,phone:String,id:Int,onsuccess: @escaping(()->())){
        
        if CheckValidation.validateAddress(name: firstname, lastName: lastname, contact: phone, country: country, city: city, address: address, state: state, postalcode: postalcode) {
            let postParam = ["firstname":firstname,"lastname":lastname,"address":address,"state":state,"city":city,"country":country,"postalcode":postalcode,"phone":phone,"id":id] as [String : Any]
            print(postParam)
            WebService.service(APIs.addAddress,param: postParam, service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        }
        
    }
    
    //MARK: - Get Address
    func getAddressApi(onsuccess: @escaping(([AddressListModelBody]?)->())){
        WebService.service(APIs.AddressListing, service: .get, showHud: true) {
            (modeldata: AddressListModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: - delete Address
    func deleteAddress(id:Int,onsuccess: @escaping(()->())){
        let postParam = ["id":id] as [String : Any]
        WebService.service(APIs.deleteAddress,param: postParam, service: .delete, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    //MARK: - default Address
    func setDefaultAddress(id:Int,onsuccess: @escaping(()->())){
        let postParam = ["id":id] as [String : Any]
        print(postParam)
        WebService.service(APIs.setDefaultUserAddress,param: postParam, service: .put, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    //MARK: - UPDATE ADDRESS
    func updateAddressApi(firstname:String,lastname:String,address:String,state:String,city:String,country:String,postalcode:String,phone:String,id:Int,onsuccess: @escaping(()->())){
        let postParam = ["firstname":firstname,"lastname":lastname,"address":address,"state":state,"city":city,"country":country,"postalcode":postalcode,"phone":phone,"id":id] as [String : Any]
        print(postParam)
        WebService.service(APIs.updateAddress,param: postParam, service: .put, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    //MARK: - categoryrequestadd
    func categoryrequestaddApi(name:String,categoryId:Int,image:UIImageView,isImage:Bool,onsuccess: @escaping(()->())){
        
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyCatName.rawValue, comment: ""))
        }else if categoryId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyParentCat.rawValue, comment: ""))
        }else if isImage == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptyImageLogo.rawValue, comment: ""))
        }else {
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imageInfo : ImageStructInfo
            imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data: image.image?.toData() ?? Data(), key: "image")
            
            let postParam = ["name":name,"categoryId":categoryId,"image":imageInfo] as [String : Any]
            print(postParam)
            WebService.service(APIs.categoryrequestadd,param: postParam, service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
                
            }
        }
        
    }
    //MARK: - categoryrequestList
    func categoryrequestListApi(onsuccess: @escaping(( [CategoryRequestListModelBody]?)->())){
        WebService.service(APIs.categoryRequestList, service: .get, showHud: true) {
            (modeldata: CategoryRequestListModel, data, json) in
            onsuccess(modeldata.body)}
    }
}
