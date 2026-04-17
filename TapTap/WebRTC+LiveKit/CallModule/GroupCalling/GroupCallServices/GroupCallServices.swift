//
//  GroupCallServices.swift
//  TapTap
//
//  Created by cqlm2 on 08/01/26.
//

import Foundation
import Combine
import UIKit

protocol GroupCallServicesProtocol {
    func startGroupCall(groupId: String, fromUserId: String, participants: [String], callType: String) -> AnyPublisher<GroupCallingModel, NetworkError>
    
    func acceptGroupCall(callId: String, roomId: String, userId: String) -> AnyPublisher<GroupCallingModel, NetworkError>
    
    func leaveGroupCall(callId: String, userId: String, reason: String) -> AnyPublisher<GroupCallingModel, NetworkError>
}

final class GroupCallServices : GroupCallServicesProtocol {
       
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func startGroupCall(groupId: String ,fromUserId: String, participants: [String], callType: String) -> AnyPublisher<GroupCallingModel, NetworkError> {
        let params: parameter = ["groupId": groupId, "fromUserId": fromUserId, "participants": participants, "callType": callType]
        return networkService.request(endpoint: .groupCallStart, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    
    func acceptGroupCall(callId: String, roomId: String, userId: String) -> AnyPublisher<GroupCallingModel, NetworkError> {
        let params = ["callId": callId, "roomId": roomId, "userId": userId]
        return networkService.request(endpoint: .groupCallAccept, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func leaveGroupCall(callId: String, userId: String, reason: String) -> AnyPublisher<GroupCallingModel, NetworkError> {
        let params = ["callId": callId, "reason": reason, "userId": userId]
        return networkService.request(endpoint: .groupCallLeave, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
}
