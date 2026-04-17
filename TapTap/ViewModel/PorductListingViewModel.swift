//
//  PorductListingViewModel.swift
//  TapTap
//
//  Created by CQL on 24/08/23.
//

import Foundation

class GetProductListingViewModel : NSObject {
    
    //post story
    func getProductListApi(subCategoryId:Int,onsuccess: @escaping(([GetProductListingModelBody]?)->())) {
        if subCategoryId == 0 {
            WebService.service(APIs.productlisting, service: .post, showHud: true) {
                (modeldata: GetProductListingModel, data, json) in
                onsuccess(modeldata.body?.reversed())
            }
        }
        else {
            let param = ["subCategoryId":subCategoryId] as [String:Any]
            print(param)
            WebService.service(APIs.productlisting, param: param,service: .post, showHud: true) {
                (modeldata: GetProductListingModel, data, json) in
                onsuccess(modeldata.body?.reversed())
            }
        }
    }
    
    func deleteProduct(_ productId: Int,onsuccess: @escaping(()->())) {
        let params = ["productId": productId]
        WebService.service(APIs.deleteProduct, param: params,service: .delete, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()
        }
    }
    
    
    func getProductListWithParamApi(categoryId:String,rating:String,price:String ,onsuccess: @escaping(([GetProductListingModelBody]?)->())) {
        let param = ["categoryId":categoryId,"rating":rating,"price":price] as [String:Any]
        print(param)
        WebService.service(APIs.productlisting, service: .post, showHud: true) {
            (modeldata: GetProductListingModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: volumeDiscount APi
    func addVolumeDiscount(name:String,categoryId:Int,originalAmount:String,startDate:Int,endDate:Int,discountAmount:String,minQuantity:String,productId:Int,onsuccess: @escaping(()->())){
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select product name", comment: ""))
        } else if categoryId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select category", comment: ""))
        } else if originalAmount.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter original amount", comment: ""))
        } else if startDate == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter start date", comment: ""))
        } else if endDate == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter end date", comment: ""))
        } else if discountAmount.trimmingCharacters(in: .whitespaces).isEmpty{
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select discount Amount", comment: ""))
        } else if minQuantity.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter minimum quantity", comment: ""))
        } else {
            let param = ["name":name,"categoryId":categoryId,"startDate":startDate,"endDate":endDate,"discountAmount":discountAmount,"minQuantity":minQuantity,"productId":productId] as [String:Any]
            print(param)
            WebService.service(APIs.volumeDiscount,param: param, service: .post, showHud: true) {
                (modeldata: NewCommonModel, data, json) in
                onsuccess()
            }
        }
    }
    
    //MARK: Edit volumeDiscount APi
    func EditVolumeDiscount(id:Int,name:String,categoryId:Int,originalAmount:String,startDate:Int,endDate:Int,discountAmount:String,minQuantity:String,productId:Int,onsuccess: @escaping(()->())){
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select product name", comment: ""))
        }else if categoryId == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select category", comment: ""))
        }else if originalAmount.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter original amount", comment: ""))
        }else if startDate == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter start date", comment: ""))
        }else if endDate == 0{
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter end date", comment: ""))
        }else if discountAmount.trimmingCharacters(in: .whitespaces).isEmpty{
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select image", comment: ""))
        }else if minQuantity.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter special offer", comment: ""))
        }else {
            let param = ["id":id,"name":name,"categoryId":categoryId,"startDate":startDate,"endDate":endDate,"discountAmount":discountAmount,"minQuantity":minQuantity,"productId":productId] as [String:Any]
            print(param)
            WebService.service(APIs.volumeDiscount,param: param, service: .put, showHud: true) {
                (modeldata: NewCommonModel, data, json) in
                onsuccess()
            }
        }
    }
    
    //MARK: Share&Earn Listing API
    var productBody: [ShareEarnBody]?
    var filterProductBody: [ShareEarnBody]?
    func shareEarnListingAPI(type: Int,categoryId:Int,onSuccess: @escaping (()->())) {
        let params = ["type":type,"categoryId":categoryId]
        WebService.service(.ratedItems,param: params,service: .post) { (response: ShareEarnModel, data, json) in
            self.productBody = response.body
            self.filterProductBody = response.body
            onSuccess()
        }
    }
}
