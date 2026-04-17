//
//  GroupCallViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 08/01/26.
//

import Foundation
import Combine

final class GroupCallViewModel {
    
    @Published private(set) var startGroupCallState: (AppState<GroupCallingBody>, String) = (.idle, "")
    @Published private(set) var acceptGroupCallState: AppState<GroupCallingBody> = .idle
    @Published private(set) var leaveGroupCallState: AppState<GroupCallingBody> = .idle
    
    
    private var cancellables = Set<AnyCancellable>()
    private let groupCallServices: GroupCallServicesProtocol
    
    init(groupCallServices: GroupCallServicesProtocol = GroupCallServices()) {
        self.groupCallServices = groupCallServices
    }
    
    deinit {
        print("GroupCallViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    
    func startGroupCall(groupId: String, fromUserId: String, participants: [String], callType: String) {
        startGroupCallState = (.loading, callType)
        self.groupCallServices.startGroupCall(groupId: groupId, fromUserId: fromUserId, participants: participants, callType: callType)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.startGroupCallState = (.failure(networkError), callType)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let body = response.body else {
                    self?.startGroupCallState = (.failure(.invalidResponse), callType)
                    return
                }
                self.startGroupCallState = (.success(body), callType)
            }.store(in: &cancellables)

    }
    
    
    func acceptGroupCall(callId: String, roomId: String, userId: String) {
        acceptGroupCallState = .loading
        self.groupCallServices.acceptGroupCall(callId: callId, roomId: roomId, userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.acceptGroupCallState = .failure(networkError)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let body = response.body else {
                    self?.acceptGroupCallState = .failure(.invalidResponse)
                    return
                }
                self.acceptGroupCallState = .success(body)
            }.store(in: &cancellables)
    }
    
    func leaveGroupCall(callId: String, userId: String, reason: String) {
        leaveGroupCallState = .loading
        self.groupCallServices.leaveGroupCall(callId: callId, userId: userId, reason: reason)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self = self else { return }
                if case .failure(let networkError) = error {
                    self.leaveGroupCallState = .failure(networkError)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let body = response.body else {
                    self?.leaveGroupCallState = .failure(.invalidResponse)
                    return
                }
                self.leaveGroupCallState = .success(body)
            }.store(in: &cancellables)
    }
    
}
