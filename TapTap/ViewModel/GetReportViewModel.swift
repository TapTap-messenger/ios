//
//  GetReportViewModel.swift
//  TapTap
//
//  Created by CQL on 17/08/23.
//

import Foundation
class GetReportViewModel : NSObject {
    
    //sales Report
    func getSalesReportApi(onsuccess: @escaping(([SalesReportBody]?)->())){
        WebService.service(APIs.get_sales_report, service: .get, showHud: true) {
            (modeldata: SalesReportModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    //Product Performance report
    func getProductPerformanceApi(onsuccess: @escaping(()->())){
        WebService.service(APIs.get_product_performance_report, service: .get, showHud: true) {
            (modeldata: HomeListModel, data, json) in
            onsuccess()
        }
    }
    //Product inventory
    func getProductInventoryApi(onsuccess: @escaping(()->())){
        WebService.service(APIs.get_product_inventory, service: .get, showHud: true) {
            (modeldata: HomeListModel, data, json) in
            onsuccess()
        }
    }
    //Sales graph
    func getSalesGraph(onsuccess: @escaping(()->())){
        WebService.service(APIs.salesGraph, service: .get, showHud: true) {
            (modeldata: HomeListModel, data, json) in
            onsuccess()
        }
    }
}
