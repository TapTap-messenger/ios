//
//  SettingsViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 12/02/26.
//

import Foundation
import Combine

final class SettingsViewModel {
    
    @Published private(set) var notiState: (AppState<NewCommonModel>, Int) = (.idle, 0)
    @Published private(set) var allowAddGroupState: (AppState<NewCommonModel>, Int) = (.idle, 0)
    
    private var cancellables = Set<AnyCancellable>()
    private let settingsServices: SettingsServicesProtocol
    
    init(homeServices: SettingsServicesProtocol = SettingsServices()) {
        self.settingsServices = homeServices
    }
    
    deinit {
        print("SettingsViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    
    func notificationStatus(status: Int) {
        notiState = (.loading, status)
        self.settingsServices.notificationStatus(status: status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let networkError) = completion {
                    notiState = (.failure(networkError), status)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.notiState = (.success(response), status)
            }.store(in: &cancellables)
    }
    
    func allowAddToGroup(status: Int) {
        allowAddGroupState = (.loading, status)
        self.settingsServices.allowAddToGroup(status: status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let networkError) = completion {
                    allowAddGroupState = (.failure(networkError), status)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.allowAddGroupState = (.success(response), status)
            }.store(in: &cancellables)
    }
    
    
}
