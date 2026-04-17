//
//  ChatViewModel.swift
//  TapTap
//
//  Created by CQL on 22/08/23.
//

import Foundation
import Combine

final class ChatViewModel  {
    
    @Published private(set) var postStoryState: AppState<AuthModel> = .idle
    @Published private(set) var storyListState: AppState<[StoryListingModelBody]> = .idle
    @Published private(set) var storyListingBody: [StoryListingModelBody] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    /// API service for authentication/profile-related requests.
    private let messageServices: MessageServicesProtocol
    
    
    init(messageServices: MessageServicesProtocol = MessageServices()) {
        self.messageServices = messageServices
    }
    
    
    deinit {
        print("HomeListViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    
    
    func postStoryApi(media:ImageStructInfo,type:Int,duration:Int) {
        postStoryState = .idle
        postStoryState = .loading
        self.messageServices.postStoryApi(media: media, type: type, duration: duration)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.postStoryState = .failure(error)
                }
                
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.postStoryState = .success(nil)
            }.store(in: &cancellables)

    }
    
    func getStoriesAPI() {
        postStoryState = .idle
        self.storyListState = .loading
        self.messageServices.getStories()
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.storyListState = .failure(error)
                }
                
            }) { [weak self] response in
                guard let self = self, let responseBody = response.body else {
                    self?.storyListState = .failure(.invalidResponse)
                    return
                }
                self.storyListState = .success(nil)
                self.storyListingBody = responseBody
            }.store(in: &cancellables)
        
    }
    
    //MARK: post story
    func postStoryApi(media:ImageStructInfo,type:Int,duration:Int,onsuccess: @escaping(()->())) {
        let postParam = ["media" :media,"type":type,"videoDuration":duration] as [String : Any]
        WebService.service(APIs.uploadStory,param: postParam, service: .post, showHud: true) {
            (modeldata: AuthModel, data, json) in
            onsuccess()
        }
    }
    
    //MARK: getApi List story
    func getStoriesAPI(onsuccess: @escaping(([StoryListingModelBody]?)->())) {
        WebService.service(APIs.storyListing, service: .get, showHud: false) {
            (modeldata: StoryListingChatModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: getApi List story
    func getFriendReqCountAPI(onsuccess: @escaping((ReqCountModelBody?)->())) {
        WebService.service(APIs.friendRequestCount, service: .get, showHud: false) {
            (modeldata: ReqCountModel, data, json) in
            onsuccess(modeldata.body)
        }
    }
    
    //MARK: uplaodImageAPi
    func uplaodChatMediaAPI(image:ImageStructInfo,mediaType:Int,thumbnail:ImageStructInfo ,onsuccess: @escaping((ImageModel)->())) {
        var params = parameter()
        if mediaType == 1 {
            params = ["image":image,"mediaType":mediaType]
        }else {
            params = ["image":image,"mediaType":mediaType,"thumbnail":thumbnail]
        }
        
        WebService.service(APIs.imageUpload,param:params, service: .post, showHud: true) {
            (modeldata: ImageModel, data, json) in
            onsuccess(modeldata)}
    }
    
    
    //MARK: Delete Story API
    func deleteStoryAPI(id: Int,onSuccess: @escaping (()->())){
        WebService.service(.deleteStory,param: ["id":id],service: .put,showHud: true) { (Model: NewCommonModel, data, any )in
            onSuccess()
        }
    }
    
    
    //MARK: Get My Story Info
    var myStoryInfoBody : [MyStoryInfoBody]?
    func getMyStoryInfo(onSuccess: @escaping (()->())){
        WebService.service(.storyViewInfo,service: .get,showHud: true) { (Model: MyStoryInfoModel, data, any ) in
            self.myStoryInfoBody = Model.body
            onSuccess()
        }
    }
    
    //MARK: Report user API
    func reportUser(user2Id: Int,comment: String,onSuccess: @escaping (()->())){
        let params : parameter = ["user2Id": user2Id,"comment": comment]
        WebService.service(.reportUser,param: params,service: .post,showHud: true) { (Model: NewCommonModel, data, any ) in
            onSuccess()
        }
    }
    
    
    
}
