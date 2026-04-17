//
//  AddShopDetails.swift
//  TapTap
//
//  Created by CQL on 04/08/23.
//

import Foundation
import UIKit

class AddShopDetailsViewModel : NSObject {
    
    func getProfile(onsuccess: @escaping((ProfileModelBody?)->())){
        
        WebService.service(APIs.getProfile,  service: .get, showHud: true){
            (modeldata: ProfileModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: - ADD SHOP
    func addShopDetail(isEdit:Bool,id:Int = 0,name:String,phone:String,country:String,region:String,postCode:String,returnPeriod:String,cancellationPeriod:String,deliveryType:String,description:String,onsuccess: @escaping((AddGeneralShopDetailsModelBody?)->())){
        
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.shopName.rawValue, comment: ""))
        }else  if phone.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPhnNo.rawValue, comment: ""))
        }else  if country.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCountry.rawValue, comment: ""))
        }else  if region.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.regionSelect.rawValue, comment: ""))
        }else  if postCode.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidPostCode.rawValue, comment: ""))
        }else  if returnPeriod.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message:NSLocalizedString("Please select return period",comment: ""))
        }else  if cancellationPeriod.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message:NSLocalizedString("Please select cancellation period",comment: ""))
        }else  if description.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message:NSLocalizedString("Please enter description",comment: ""))
        } else {
            var postParam = parameter()
            postParam  = ["name":name,"phone":phone,"country":country,"region":region,"postCode":postCode,"returnPeriod":returnPeriod,"cancellationPeriod":cancellationPeriod,"deliveryType":deliveryType,"description":description] as [String : Any]
            if isEdit{
                postParam["id"] = id
            }
            
        print(postParam)
            WebService.service(APIs.add_general_shop_details, param: postParam, service: isEdit == true ? .put : .post, showHud: true) {
            (modeldata: AddGeneralShopDetailsModel, data, json) in
            onsuccess(modeldata.body)}
        }
    }

    //MARK: - PICK UP  ADDRESS
    func pickupAddressPostApi(id:Int,first_name:String,last_name:String,phone_number:String,shop_address:String,shop_number:String,state:String,city:String,zipCode:Int,country2:String,onsuccess: @escaping(()->())){
        if first_name == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidFirstName.rawValue, comment: ""))
        }
        else if last_name == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidSecondName.rawValue, comment: ""))
        }
//        else if phone_number == "" {
//            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.phoneNumberError.rawValue, comment: ""))
//        }
        else if shop_address == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.shopAddress.rawValue, comment: ""))
        }
//        else if shop_number == "" {
//            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.shopNumber.rawValue, comment: ""))
//        }
        else if state == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidState.rawValue, comment: ""))
        }
        else if city == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCity.rawValue, comment: ""))
        }
        else if zipCode == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidZipCode.rawValue, comment: ""))
        }
        else if country2 == "" {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidCountry.rawValue, comment: ""))
        }
        else {
            let postParam = ["id":id,"first_name":first_name,"last_name":last_name,"phone_number":phone_number,"shop_address":shop_address,"shop_number":shop_number,"state":state,"city":city,"zipCode":zipCode,"country2":country2] as [String : Any]
            print(postParam)
            WebService.service(APIs.add_shop_address_detail, param: postParam, service: .put, showHud: true) {
                (modeldata: AddGeneralShopDetailsModel, data, json) in
                onsuccess()}
        }
    }
    
   
    
    //Upload Image media
    func upload_media(id:Int,bannerImage:UIImageView,logo:UIImageView,onsuccess: @escaping(()->())){
        
        //banner image
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat.fullDate.rawValue
        let date = formatter.string(from: Date())
        let imageInfo : ImageStructInfo
        imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data: bannerImage.image?.toData() ?? Data(), key: "bannerImage")
        
        //logo image
        let formatter1 = DateFormatter()
        formatter1.dateFormat = dateFormat.fullDate.rawValue
        let date1 = formatter1.string(from: Date())
        let imageInfo1 : ImageStructInfo
        imageInfo1 = ImageStructInfo.init(fileName: "Img\(date1).jpeg", type: "jpeg", data: logo.image?.toData() ?? Data(), key: "logo")
        
        let postParam = ["id":id,"bannerImage":imageInfo,"logo":imageInfo1] as [String :Any]
        WebService.service(APIs.upload_media, param: postParam, service: .put, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()}
    }
    
    //ShopListingModel
    //Shop list 
    func shoplist(onsuccess: @escaping((ShopListingModelBody?)->())){
        WebService.service(APIs.shopListing,service: .get, showHud: true) {
            (modeldata: ShopListingModel, data, json) in
            onsuccess(modeldata.body)}
    }
}
