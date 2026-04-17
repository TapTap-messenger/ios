//
//  XirsysIceServerViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 07/01/26.
//

import Foundation
import Combine
import UIKit
import WebRTC

final class XirsysIceServerViewModel {
    
    @Published private(set) var iceServerState: AppState<IceServersModel> = .idle
    @Published private(set) var RTCIceServers: [RTCIceServer] = []
    
    let optionalIceServer : [RTCIceServer] = [
            RTCIceServer(urlStrings: ["stun:stun.l.google.com:19302"]),
            RTCIceServer(urlStrings: ["turn:relay1.expressturn.com:3478?transport=udp"],username: "000000002075263088",credential: "xmPWoh9xsxIWAd5eyLksm70GT7M="),
            RTCIceServer(urlStrings: ["turns:relay1.expressturn.com:5349?transport=tcp"],username: "000000002075263088",credential: "xmPWoh9xsxIWAd5eyLksm70GT7M=")
    ]
    
    private var cancellables = Set<AnyCancellable>()
    private let iceServerServices: XirsysIceServerServicesProtocol
    
    init(iceServerServices: XirsysIceServerServicesProtocol = XirsysIceServerServices()) {
        self.iceServerServices = iceServerServices
    }
    
    deinit {
        print("XirsysIceServerViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    
    func getIceServer() {
        self.iceServerState = .loading
        self.iceServerServices.getIceServer()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.iceServerState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.iceServerState = .failure(.invalidResponse)
                    return
                }
                self.RTCIceServers = makeRTCIceServers(from: contentBody)
                self.iceServerState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func getIceServerAPI(completion: @escaping (Result<[RTCIceServer], NetworkError>) -> Void) {

        self.iceServerServices.getIceServer()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] success in
                guard let _ = self else { return }
                if case .failure(let error) = success {
                    completion(.failure(error))
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    completion(.failure(.invalidResponse))
                    return
                }
                let iceServers = makeRTCIceServers(from: contentBody)
                self.RTCIceServers = iceServers
                completion(.success(iceServers))
            }.store(in: &cancellables)
    }
    
    
    func makeRTCIceServers(from body: IceServerBody?) -> [RTCIceServer] {
        guard let iceBody = body?.iceServers, let urls = iceBody.urls else {
            return []
        }

        let rtcIceServer = RTCIceServer(urlStrings: urls, username: iceBody.username, credential: iceBody.credential)

        return [rtcIceServer]
    }

    
    
}
