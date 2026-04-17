//
//  HomeListViewModel.swift
//  TapTap
//
//  Created by CQL on 02/08/23.
//

import Foundation
import Combine


final class HomeListViewModel {
    
    @Published private(set) var trendsState: AppState<HomeListModel> = .idle
    @Published private(set) var showsState: AppState<StoryListingModel> = .idle
    @Published private(set) var reportState: AppState<NewCommonModel> = .idle
    @Published private(set) var trendsBody: [HomeListModelBody] = []
    @Published private(set) var showsBody: [StoryModelLocal] = []
    private var allShows: [StoryModelLocal] = []
    private var allTrends: [HomeListModelBody] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    /// API service  requests.
    private let homeServices: HomeServicesProtocol
    
    init(homeServices: HomeServicesProtocol = HomeServices()) {
        self.homeServices = homeServices
    }
    
    deinit {
        print("HomeListViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    func getPublicTrends() {
        trendsState = .loading
        self.homeServices.getPublicTrends()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.trendsState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.trendsState = .failure(.invalidResponse)
                    return
                }
                self.trendsBody = contentBody
                self.allTrends = contentBody
                self.trendsState = .success(response)
                
            }.store(in: &cancellables)
        
    }
    
    /// Local search on fetched data
    func searchTrends(query: String) {
        guard !query.isEmpty else {
            self.trendsBody = self.allTrends  // reset if query empty
            return
        }
        
        self.trendsBody = self.allTrends.filter { trend in
            trend.username?.localizedCaseInsensitiveContains(query) == true
        }
    }
    
    
    /// Shuffle trends list
    func shuffleTrendsListing(index: Int) {
        if self.trendsBody.count > 0 {
            let prefix = self.trendsBody.prefix(index)
            self.trendsBody.removeFirst(index)
            self.trendsBody.append(contentsOf: prefix)
        }
    }
    
    
    func getPrivateShows() {
        showsState = .loading
        self.homeServices.getPrivateShows()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.showsState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.showsState = .failure(.invalidResponse)
                    return
                }
                
                self.showsBody = contentBody.flatMap { item in
                    (item.stories ?? []).enumerated().map { (index,story) in
                        StoryModelLocal(
                            id: story.id ?? 0,
                            media: story.media ?? "",
                            videoDuration: story.videoDuration ?? "",
                            type: story.type ?? 0,
                            created: story.created ?? 0,
                            user: item.user,
                            storyCount: item.stories?.count,
                            storyIndex: index
                        )
                    }
                }
                self.allShows = self.showsBody
                self.showsState = .success(response)
                
            }.store(in: &cancellables)
        
    }
    
    
    func shufflePrivateShows(userId: Int) {
        if self.showsBody.count > 0 {
            if let index = self.showsBody.firstIndex(where: {$0.user?.id == userId}) {
                let storyPrefix = self.showsBody.prefix(index)
                self.showsBody.removeFirst(index)
                self.showsBody.append(contentsOf: storyPrefix)
            }
        }
    }
    
    func serializePrivateShows(index: Int) {
        if self.showsBody.count > 0 {
            guard index < self.showsBody.count else { return }
            let targetStory = self.showsBody[index]
            guard let userId = targetStory.user?.id else { return }
            let sameUserStories = self.showsBody.filter { $0.user?.id == userId && $0.id != targetStory.id }
            let otherStories = self.showsBody.filter { $0.user?.id != userId }
            self.showsBody = [targetStory] + sameUserStories + otherStories
            let groupedByUser = Dictionary(grouping: self.showsBody, by: { $0.user?.id })
            
            self.showsBody = self.showsBody.map { item in
                if let userId = item.user?.id,
                   let userStories = groupedByUser[userId],
                   let index = userStories.firstIndex(where: { $0.id == item.id }) {
                    var updatedItem = item
                    updatedItem.storyIndex = index
                    updatedItem.storyCount = userStories.count
                    return updatedItem
                }
                return item
            }
        }
    }
    
    
    func searchShows(query: String) {
        guard !query.isEmpty else {
            self.showsBody = self.allShows  // reset if query empty
            return
        }
        
        self.showsBody = self.allShows.filter { trend in
           (trend.user?.username?.localizedCaseInsensitiveContains(query) == true) || (trend.user?.username?.localizedCaseInsensitiveContains(query) == true)
        }
    }
    
    func reportPost(postId: Int, comment: String,type:Int) {
        reportState = .loading
        self.homeServices.reportPostAPI(postId: postId, comment: comment, type: type)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.reportState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.reportState = .success(response)
            }.store(in: &cancellables)
        
        
    }
    
    
}
