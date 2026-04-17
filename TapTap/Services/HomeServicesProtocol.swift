//
//  HomeServicesProtocol.swift
//  TapTap
//
//  Created by cqlm2 on 21/08/25.
//

import Foundation
import Combine

protocol HomeServicesProtocol {
    
    func getPublicTrends() -> AnyPublisher<HomeListModel, NetworkError>
    
    func getPrivateShows() -> AnyPublisher<StoryListingModel, NetworkError>
    
    func reportPostAPI(postId: Int, comment: String,type:Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
}

final class HomeServices: HomeServicesProtocol {
      
    /// Network layer dependency for making API calls.
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    
    func getPublicTrends() -> AnyPublisher<HomeListModel, NetworkError> {
        let param: requestParameters = ["type": 2]
        return networkService.request(endpoint: .getallposts, method: .post, parameters: param, urlAppendData: nil, headers: nil)
    }
    
    func getPrivateShows() -> AnyPublisher<StoryListingModel, NetworkError> {
        let param: requestParameters = ["type": 1]
        return networkService.request(endpoint: .getallposts, method: .post, parameters: param, urlAppendData: nil, headers: nil)
    }
    
    //type -> 1 for post , 2 for story
    func reportPostAPI(postId: Int, comment: String, type: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let param : requestParameters = ["postId": postId, "comment": comment, "type": type]
        return networkService.request(endpoint: .reportPost, method: .post, parameters: param, urlAppendData: nil, headers: nil)
    }
    
    
}
