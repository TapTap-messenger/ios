//
//  SimilarProductViewModel.swift
//  TapTap
//
//  Created by CQL on 18/10/23.
//

import Foundation
import UIKit

class SimilarProductViewModel : NSObject {
    
   
    func similarProductPost(name:String,recommandationName:String,price : String ,isImage:Bool,image:UIImageView,onsuccess: @escaping(()->())){
        if isImage == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select image", comment: ""))
        }else if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter product name", comment: ""))
        }else if recommandationName.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter recommendation product name", comment: ""))
        }else if price.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter price", comment: ""))
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imageInfo : ImageStructInfo
            imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data:  image.image?.toData() ?? Data(), key: "image")
            
            let postParam = ["name":name,"recommandationName":recommandationName,"price":price,"image":imageInfo] as [String : Any]
            
            WebService.service(APIs.similarProduct,param: postParam,service: .post, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()
                
            }
        }
    
    }
    
    func editSimilarPorduct(name:String,recommandationName:String,price : String ,image:UIImageView,id:Int,onsuccess: @escaping(()->())){
         if name.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter product name", comment: ""))
        }else if recommandationName.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter recommendation product name", comment: ""))
        }else if price.trimmingCharacters(in: .whitespaces).isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter price", comment: ""))
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            let imageInfo : ImageStructInfo
            imageInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type: "jpeg", data:  image.image?.toData() ?? Data(), key: "image")
            
            let postParam = ["name":name,"recommandationName":recommandationName,"price":price,"image":imageInfo,"id":id] as [String : Any]
            
            WebService.service(APIs.similarProduct,param: postParam,service: .put, showHud: true) {
                (modeldata: AuthModel, data, json) in
                onsuccess()}
        }
        
    }
    
    func getSimilarPorduct(onsuccess: @escaping(( [SimilarProductModelBody]?)->())){
        WebService.service(APIs.similarProduct,service: .get, showHud: true) {
            (modeldata: SimilarProductModel, data, json) in
            onsuccess(modeldata.body)}
    }
    
    //MARK: Delete similar product
    func deleteSimilarProduct(id:Int,onsuccess: @escaping(()->())){
        let params = ["id":id]
        WebService.service(APIs.similarProduct,param: params,service: .delete, showHud: true) {
            (modeldata: NewCommonModel, data, json) in
            onsuccess()}
    }
    
}
