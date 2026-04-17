//
//  LiveKitViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 02/03/26.
//

import Foundation
import Combine

final class LiveKitViewModel {
    
    @Published private(set) var startCallState: (AppState<CallBody>, LiveKitCallMode) = (.idle, .video)
    @Published private(set) var leaveCallState: AppState<NewCommonModel> = .idle
    @Published private(set) var acceptCallState: AppState<CallBody> = .idle
    @Published private(set) var inviteCallState: (AppState<NewCommonModel>, [String]) = (.idle, [])
    
    private var cancellables = Set<AnyCancellable>()
    private let callServices: LiveKitCallServicesProtocol
    
    init(callServices: LiveKitCallServicesProtocol = LiveKitCallServices()) {
        print("LiveKitViewModel initialized")
        self.callServices = callServices
    }
    
    deinit {
        print("LiveKitViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    
    func startOneToOneCall(toUserId: String, callType: LiveKitCallMode) {
        self.startCallState = (.loading, callType)
        self.callServices.startOneToOneCall(toUserId: toUserId, callType: callType)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.startCallState = (.failure(networkError), callType)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let body = response.body else {
                    self?.startCallState = (.failure(.invalidResponse), callType)
                    return
                }
                self.startCallState = (.success(body), callType)
            }.store(in: &cancellables)
    }
    
    
    func acceptOneToOneCall(callId: String) {
        acceptCallState = .loading
        self.callServices.acceptOneToOneCall(callId: callId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.acceptCallState = .failure(networkError)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let body = response.body else {
                    self?.acceptCallState = .failure(.invalidResponse)
                    return
                }
                self.acceptCallState = .success(body)
            }.store(in: &cancellables)
    }
    
    func leaveOneToOneCall(callId: String, invitedUserIds: [Int]) {
        leaveCallState = .loading
        self.callServices.leaveOneToOneCall(callId: callId, invitedUserIds: invitedUserIds)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.leaveCallState = .failure(networkError)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let _ = response.body else {
                    self?.leaveCallState = .failure(.invalidResponse)
                    return
                }
                self.leaveCallState = .success(response)
            }.store(in: &cancellables)
    
    }
 
    func addParticipantToCall(callId: String, participants: [String]) {
        self.inviteCallState = (.loading, participants)
        self.callServices.addParticipantToCall(callId: callId, participants: participants)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.inviteCallState = (.failure(networkError), participants)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else {
                    self?.inviteCallState = (.failure(.invalidResponse), participants)
                    return
                }
                self.inviteCallState = (.success(response), participants)
            }.store(in: &cancellables)
    }
    
    func resetInviteState() {
        inviteCallState = (.idle, [])
    }
    
}
