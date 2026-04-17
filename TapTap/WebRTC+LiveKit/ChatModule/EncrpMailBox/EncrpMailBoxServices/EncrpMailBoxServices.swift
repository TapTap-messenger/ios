//
//  EncrpMailBoxServices.swift
//  TapTap
//
//  Created by cqlm2 on 07/11/25.
//

import Foundation
import Combine
import UIKit

protocol EncrpMailBoxServicesProtocol {
    
    func storeMailBoxAPI(recipientPK: String, topic: String, ciphertextBlob: String) -> AnyPublisher<StoreMailboxModel, NetworkError>
    
    func getListMailBoxAPI(recipientPK: String) -> AnyPublisher<ListMailboxModel, NetworkError>
    
    func deleteMailBoxAPI(ids: [String], recipientPk: String) -> AnyPublisher<DeleteMailboxModel, NetworkError>
    
}

final class EncrpMailBoxServices : EncrpMailBoxServicesProtocol {
   
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    
    func storeMailBoxAPI(recipientPK: String, topic: String, ciphertextBlob: String) -> AnyPublisher<StoreMailboxModel, NetworkError> {
        
        let body: [String: Any] = ["recipient_pk": recipientPK, "topic": topic, "ciphertext_blob": ciphertextBlob]
        
        guard let rawData = try? JSONSerialization.data(withJSONObject: body) else {
                return Fail(error: NetworkError.validationError("Invalid JSON body"))
                    .eraseToAnyPublisher()
            }
        
        let params = ["rawBody": rawData]
        return networkService.request(endpoint: .storeMailBox, method: .post, parameters: params, urlAppendData: nil, headers: ["Content-Type": "application/json"])
    }
    
    func getListMailBoxAPI(recipientPK: String) -> AnyPublisher<ListMailboxModel, NetworkError> {
        let params = ["recipient_pk": recipientPK]
        return networkService.request(endpoint: .listMailBox, method: .get, parameters: params, urlAppendData: nil, headers: nil)
    }
    
  
    func deleteMailBoxAPI(ids: [String], recipientPk: String) -> AnyPublisher<DeleteMailboxModel, NetworkError> {
        
        let body: [String: Any] = ["ids": ids, "recipient_pk": recipientPk]
        
        guard let rawData = try? JSONSerialization.data(withJSONObject: body) else {
                return Fail(error: NetworkError.validationError("Invalid JSON body"))
                    .eraseToAnyPublisher()
            }
        
        let params = ["rawBody": rawData]
        
        return networkService.request(endpoint: .deleteMailBox, method: .delete, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    
}
