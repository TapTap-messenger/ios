//
//  LiveKitCallServices.swift
//  TapTap
//
//  Created by cqlm2 on 02/03/26.
//

import Foundation
import Combine

protocol LiveKitCallServicesProtocol {
    
    func startOneToOneCall(toUserId: String, callType: LiveKitCallMode) -> AnyPublisher<OneToOneCallModel, NetworkError>
    
    func acceptOneToOneCall(callId: String) -> AnyPublisher<OneToOneCallModel, NetworkError>
    
    func rejectOneToOneCall(callId: String) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func leaveOneToOneCall(callId: String, invitedUserIds: [Int]) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func addParticipantToCall(callId: String, participants: [String]) -> AnyPublisher<NewCommonModel, NetworkError>
}

final class LiveKitCallServices : LiveKitCallServicesProtocol {

    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    
    func startOneToOneCall(toUserId: String, callType: LiveKitCallMode) -> AnyPublisher<OneToOneCallModel, NetworkError> {
        let params = ["fromUserId": String(Store.userDetails?.id ?? 0), "toUserId": toUserId, "callType": callType.rawValue]
        return networkService.request(endpoint: .oneToOneCallStart, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func acceptOneToOneCall(callId: String) -> AnyPublisher<OneToOneCallModel, NetworkError> {
        let params = ["userId": String(Store.userDetails?.id ?? 0), "callId": callId]
        return networkService.request(endpoint: .oneToOneCallAccept, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func rejectOneToOneCall(callId: String) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["userId": String(Store.userDetails?.id ?? 0), "callId": callId]
        return networkService.request(endpoint: .oneToOneCallReject, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func leaveOneToOneCall(callId: String, invitedUserIds: [Int]) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params: parameter = ["userId": String(Store.userDetails?.id ?? 0), "callId": callId, "invitedUserIds": invitedUserIds]
        return networkService.request(endpoint: .oneToOneCallLeave, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func addParticipantToCall(callId: String, participants: [String]) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params: parameter = ["userId": String(Store.userDetails?.id ?? 0), "callId": callId, "participants": participants]
        return networkService.request(endpoint: .oneToOneAddParticipant, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
}
