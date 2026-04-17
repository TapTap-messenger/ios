//
//  AddSpecialOfferViewModel.swift
//  TapTap
//
//  Created by CQL on 17/10/23.
//

import Foundation
import UIKit

class AddSpecialOfferViewModel : NSObject {
    
    //post special offer
    func addSpecialOffer(title:String,productId:Int,categoryId:Int,amount:String,startDate:String,endDate:String,image:UIImageView,isImage:Bool,specialoffer:String,onsuccess: @escaping(()->())) {
      
        
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter title", comment: ""))
        }else if productId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select product", comment: ""))
        }else if categoryId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select category", comment: ""))
        }else if amount.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter original amount", comment: ""))
        }else if startDate.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter start date", comment: ""))
        }else if endDate.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter end date", comment: ""))
        }else if isImage == false{
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select image", comment: ""))
        }else if specialoffer.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter special offer", comment: ""))
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imageInfo : ImageStructInfo
            imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data: image.image?.toData() ?? Data(), key: "image")
            let postParam = ["title" :title,"productId":productId,"categoryId":categoryId,"amount":amount,"startDate":startDate,"endDate":endDate,"image":imageInfo,"specialoffer":specialoffer] as [String : Any]
            print(postParam)
            WebService.service(APIs.specialoffersadd, param: postParam,service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
            }
        }
        
    }
    
    
    func editSpecialOffer(id:Int,title:String,productId:Int,categoryId:Int,amount:String,startDate:String,endDate:String,image:UIImageView,isImage:Bool,specialoffer:String,onsuccess: @escaping(()->())) {
        
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter title", comment: ""))
        }else if productId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select product", comment: ""))
        }else if categoryId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select category", comment: ""))
        }else if amount.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter original amount", comment: ""))
        }else if startDate.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter start date", comment: ""))
        }else if endDate.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter end date", comment: ""))
        }else if isImage == false{
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select image", comment: ""))
        }else if specialoffer.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter special offer", comment: ""))
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imageInfo : ImageStructInfo
            imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data: image.image?.toData() ?? Data(), key: "image")
            let postParam = ["id":id,"title" :title,"productId":productId,"categoryId":categoryId,"amount":amount,"startDate":startDate,"endDate":endDate,"image":imageInfo,"specialoffer":specialoffer] as [String : Any]
            print(postParam)
            WebService.service(APIs.specialoffersupdate, param: postParam,service: .put, showHud: true) {
                (modeldata: NewCommonModel, data, json) in
                onsuccess()
            }
        }
        
    }
    
    
    //get special offer
    func getSpecialofferlistingApi(startDate:Int,endDate:Int,onsuccess: @escaping(([GetSpecialOfferListingBody]?)->())){
        
        var params = parameter()
        if startDate != 0 || endDate != 0 {
            params = ["startDate":startDate,"endDate":endDate]
        }
        
        WebService.service(APIs.specialofferlisting, param: params, service: .post, showHud: true){
            (modeldata: GetSpecialOfferListing, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: Delete special offer
    func deleteSplOffer(id:Int,onsuccess: @escaping(()->())){
        let params = ["id":id]
        WebService.service(.specialoffersdelete,param: params,service: .delete) { (resp:NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
}
