//
//  SettingsServicesProtocol.swift
//  TapTap
//
//  Created by cqlm2 on 12/02/26.
//

import Foundation
import Combine

protocol SettingsServicesProtocol {
    
    func notificationStatus(status: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    func allowAddToGroup(status: Int) -> AnyPublisher<NewCommonModel, NetworkError>
}

final class SettingsServices : SettingsServicesProtocol {
    
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func notificationStatus(status: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["notificationStatus": status]
        return networkService.request(endpoint: .notificationOnOff, method: .put, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func allowAddToGroup(status: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupStatus": status]
        return networkService.request(endpoint: .allowAddToGroup, method: .put, parameters: params, urlAppendData: nil, headers: nil)
    }
    
}
