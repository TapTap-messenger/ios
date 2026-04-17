//
//  XirsysIceServerServices.swift
//  TapTap
//
//  Created by cqlm2 on 07/01/26.
//

import Foundation
import Combine
import UIKit

protocol XirsysIceServerServicesProtocol {
    func getIceServer() -> AnyPublisher<IceServersModel, NetworkError>
}

final class XirsysIceServerServices : XirsysIceServerServicesProtocol {
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func getIceServer() -> AnyPublisher<IceServersModel, NetworkError> {
        return networkService.request(endpoint: .getIceServer, method: .get, parameters: nil, urlAppendData: nil, headers: nil)
    }
}
