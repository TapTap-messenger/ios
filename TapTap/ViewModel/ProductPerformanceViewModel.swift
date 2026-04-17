//
//  ProductPerformanceViewModel.swift
//  TapTap
//
//  Created by CQL on 26/10/23.
//

import Foundation

class ProductPerformanceViewModel : NSObject  {
    
    func getProdiuctPerformance(onsuccess: @escaping((ProductPerformanceModelBody?)->())){
        WebService.service(APIs.get_product_performance_report,service: .get, showHud: true) {
            (modeldata: ProductPerformanceModel, data, json) in
            onsuccess(modeldata.body)}
    }
}
