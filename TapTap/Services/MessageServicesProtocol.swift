//
//  MessageServicesProtocol.swift
//  TapTap
//
//  Created by cqlm2 on 26/08/25.
//

import Foundation
import Combine
import MapKit

protocol MessageServicesProtocol {
    
    func postStoryApi(media: ImageStructInfo, type: Int, duration: Int) -> AnyPublisher<AuthModel, NetworkError>
    
    func getStories() -> AnyPublisher<StoryListingChatModel, NetworkError>
}


final class MessageServices : MessageServicesProtocol {
    
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    
    func postStoryApi(media: ImageStructInfo, type: Int, duration: Int) -> AnyPublisher<AuthModel, NetworkError> {
        let postParam : requestParameters =  ["media": media, "type": type, "videoDuration": duration]
        return networkService.request(endpoint: .uploadStory, method: .post, parameters: postParam, urlAppendData: nil, headers: nil)
    }
    
    
    func getStories() -> AnyPublisher<StoryListingChatModel, NetworkError> {
        return networkService.request(endpoint: .storyListing, method: .get, parameters: nil, urlAppendData: nil, headers: nil)
    }
    
}
