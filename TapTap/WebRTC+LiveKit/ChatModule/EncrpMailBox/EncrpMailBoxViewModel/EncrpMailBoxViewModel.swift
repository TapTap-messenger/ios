//
//  EncrpMailBoxViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 07/11/25.
//

import Foundation
import Combine
import UIKit

final class EncrpMailBoxViewModel {
    
    @Published private(set) var mailBoxStoreState: ((AppState<StoreMailboxModel>), Int, Bool) = (.idle, 0, true)
    @Published private(set) var mailBoxListState: AppState<ListMailboxModel> = .idle
    
    private var cancellables = Set<AnyCancellable>()
    private let mailBoxServices: EncrpMailBoxServicesProtocol
    
    init(mailBoxServices: EncrpMailBoxServicesProtocol = EncrpMailBoxServices()) {
        self.mailBoxServices = mailBoxServices
    }
    
    deinit {
        print("EncrpMailBoxViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    func saveMailBoxAPI(recipientPK: String, topic: String, ciphertextBlob: String, messageType: Int, sendPush: Bool) {
        mailBoxStoreState = (.loading, messageType, sendPush)
        
        self.mailBoxServices.storeMailBoxAPI(recipientPK: recipientPK, topic: topic, ciphertextBlob: ciphertextBlob)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.mailBoxStoreState = (.failure(error), messageType, sendPush)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let _ = response.recipients else {
                    self?.mailBoxStoreState = (.failure(.invalidResponse), messageType, sendPush)
                    return
                }
                self.mailBoxStoreState = (.success(response), messageType, sendPush)
            }.store(in: &cancellables)
    }
    
    func getMailBoxItems(recipientPK: String) {
        mailBoxListState = .loading
        
        self.mailBoxServices.getListMailBoxAPI(recipientPK: recipientPK)
            .subscribe(on: DispatchQueue.global(qos: .userInitiated))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.mailBoxListState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let _ = response.items else {
                    self?.mailBoxListState = .failure(.invalidResponse)
                    return
                }
                self.mailBoxListState = .success(response)
            }.store(in: &cancellables)
    }
    
    func deleteMailBoxAPI(ids: [String], recipientPk: String) {
        self.mailBoxServices.deleteMailBoxAPI(ids: ids, recipientPk: recipientPk)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let _ = self else { return }
                if case .failure(let error) = completion {
                    print("deleteMailBoxAPI1---",error)
                }
            } receiveValue: { [weak self] response in
                guard let _ = self else {
                    print("deleteMailBoxAPI2---",response)
                    return
                }
                
            }.store(in: &cancellables)
    }
    
}

