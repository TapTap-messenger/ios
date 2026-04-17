//
//  GroupChatViewModel.swift
//  TapTap
//
//  Created by cqlm2 on 15/09/25.
//

import Foundation
import Combine
import UIKit

final class GroupChatViewModel {
    
    @Published private(set) var friendListState: AppState<FriendListModel> = .idle
    @Published private(set) var createGroupState: AppState<CreateGroupModel> = .idle
    @Published private(set) var editGroupState: AppState<NewCommonModel> = .idle
    @Published private(set) var groupDetailState: AppState<GroupInfoModel> = .idle
    @Published private(set) var groupListState: AppState<GroupChatListModel> = .idle
    @Published private(set) var addMemberState: AppState<NewCommonModel> = .idle
    @Published private(set) var removeMemberState: AppState<NewCommonModel> = .idle
    @Published private(set) var leaveGroupState: AppState<NewCommonModel> = .idle
    @Published private(set) var joinGroupState: AppState<NewCommonModel> = .idle
    @Published private(set) var reqToJoinGroupState: AppState<NewCommonModel> = .idle
    @Published private(set) var respondeToGroupReqState: AppState<NewCommonModel> = .idle
    @Published private(set) var groupReqListState: AppState<GroupRequestsModel> = .idle
    @Published private(set) var deleteGroupState: AppState<NewCommonModel> = .idle
    
    @Published private(set) var friendListBody: [FriendListModelBody] = []
    @Published private(set) var groupListBody: [GroupChatListBody] = []
    var filterGroupListBody: [GroupChatListBody] = []
    @Published private(set) var groupReqListBody: [GroupRequestsBody] = []
    @Published private(set) var groupDetailBody: GroupInfoBody?
    
    @Published private(set) var groupedFriends: [(key: String, value: [FriendListModelBody])] = []
    private(set) var allFriend: [FriendListModelBody] = []
    
    
    private var groupMembers: [GroupMember] = []
    private var cancellables = Set<AnyCancellable>()
    private let groupServices: GroupChatServicesProtocol
    
    init(groupServices: GroupChatServicesProtocol = GroupChatServices()) {
        print("GroupChatViewModel initialized")
        self.groupServices = groupServices
    }
    
    deinit {
        print("GroupChatViewModel deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    func getFriendList() {
        friendListState = .loading
        self.groupServices.getFriendList()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.friendListState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.friendListState = .failure(.invalidResponse)
                    return
                }
                
                self.allFriend = contentBody.filter({$0.userId != nil}).sorted {
                    ($0.userName ?? "").localizedStandardCompare($1.userName ?? "") == .orderedAscending
                }
                self.friendListBody = self.allFriend
                self.groupedFriends = self.makeGroupedFriends(from: self.allFriend)
                
                self.friendListState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func searchFriends(query: String) {
        let list: [FriendListModelBody]
        if query.isEmpty {
            list = allFriend
        } else {
            list = allFriend.filter {
                $0.userName?.localizedCaseInsensitiveContains(query) == true
            }
        }
        self.friendListBody = list
        self.groupedFriends = makeGroupedFriends(from: list)
    }
    
    private func makeGroupedFriends(from list: [FriendListModelBody]) -> [(key: String, value: [FriendListModelBody])] {
        let groupedDict = Dictionary(grouping: list) { friend -> String in
            guard let firstChar = friend.userName?.first else { return "#" }
            return String(firstChar).uppercased()
        }
        
        return groupedDict
            .map { (key: $0.key, value: $0.value.sorted { ($0.userName ?? "") < ($1.userName ?? "") }) }
            .sorted {
                if $0.key == "#" { return false }   // "#" should come last
                if $1.key == "#" { return true }    // "#" should come last
                return $0.key < $1.key              // otherwise normal A–Z
            }
    }

    
    
    func createGroupAPI(image: UIImage, name: String, memberIds: String, description: String, groupType: Int, msgType: Int, saveContent: Int, category: String, subCategory: String) {
        
        if let error = self.validateAddGroup(image: image, name: name, description: description, category: category, subCategory: subCategory) {
            createGroupState = .validationError(error)
            return
        }
        
        createGroupState = .loading
        
        self.groupServices.createGroupAPI(image: image, name: name, memberIds: memberIds, description: description, groupType: groupType, msgType: msgType, saveContent: saveContent, category: category, subCategory: subCategory)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.createGroupState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.createGroupState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func editGroupInfoAPI(groupId: Int,isPhotoUpdate: Bool,image: UIImage,name: String,description: String,groupType: Int,msgType: Int,saveContent: Int,sendMessage: Int,sendMedia: Int,addMember: Int,pinMessage: Int,messageInterval: Int) {
        
        if let error = self.validateEditGroup(image: image, name: name, description: description) {
            editGroupState = .validationError(error)
            return
        }
        
        editGroupState = .loading
        
        self.groupServices.editGroupAPI(groupId: groupId, isPhotoUpdate: isPhotoUpdate, image: image, name: name, description: description, groupType: groupType, msgType: msgType, saveContent: saveContent, sendMessage: sendMessage, sendMedia: sendMedia, addMember: addMember, pinMessage: pinMessage, messageInterval: messageInterval)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.editGroupState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.editGroupState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func getGroupList(type: Int) {
        
        self.groupListState = .loading
        self.groupServices.getGroupList(type: type)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.groupListState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.groupListState = .failure(.invalidResponse)
                    return
                }
                
                let sortedList: [GroupChatListBody]
                if type == 2 {
                    sortedList = contentBody.sorted(by: { ($0.memberCount ?? 0) > ($1.memberCount ?? 0) })
                } else {
                    sortedList = contentBody.reversed()
                }
                
                let listWithLastMessage = sortedList.map { group -> GroupChatListBody in
                    var updatedGroup = group
                    if let lastMsg = CoreDataHelper.shared.fetchLastGroupMessage(for: String(group.groupID ?? 0)) {
                        updatedGroup.lastMessageTime = lastMsg.timestamp
                    }
                    return updatedGroup
                }
                let finalSorted = listWithLastMessage.sorted {
                    ($0.lastMessageTime ?? 0) > ($1.lastMessageTime ?? 0)
                }

                self.groupListBody = finalSorted
                self.filterGroupListBody = finalSorted
                
                self.groupListState = .success(response)
            }.store(in: &cancellables)
    }

    func filterGroupForAdmin() {
        guard !groupListBody.isEmpty else { return }
        self.groupListBody = self.groupListBody.filter { $0.isAdmin == 1 }
    }

    
    
    func filterGroupListBody(category: String?, subCategory: String?, searchKeyword: String?) {

        let categoryKey = (category ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let subCategoryKey = (subCategory ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let searchKey = (searchKeyword ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let isOnlySearch = searchKey.isEmpty == false &&
                           categoryKey.isEmpty &&
                           subCategoryKey.isEmpty

        if categoryKey.isEmpty && subCategoryKey.isEmpty && searchKey.isEmpty {
            self.groupListBody = self.filterGroupListBody
            return
        }

        self.groupListBody = self.filterGroupListBody.filter { val in

            let matchCategory = categoryKey.isEmpty ||
                (val.categoryName?.lowercased().contains(categoryKey) ?? false)

            let matchSubCategory = subCategoryKey.isEmpty ||
                (val.subCategoryName?.lowercased().contains(subCategoryKey) ?? false)

            let matchSearch =
                (val.groupName?.lowercased().contains(searchKey) ?? false) ||
                (val.categoryName?.lowercased().contains(searchKey) ?? false) ||
                (val.subCategoryName?.lowercased().contains(searchKey) ?? false) ||
                (val.description?.lowercased().contains(searchKey) ?? false)

            if isOnlySearch {
                return matchSearch
            } else {
                return matchSearch || (matchCategory && matchSubCategory)
            }
        }
    }



    
    func getGroupDetails(groupId: Int, status: Int = 1) {
        groupDetailState = .loading
        self.groupServices.getGroupDetail(groupId: groupId, status: status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.groupDetailState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.groupDetailState = .failure(.invalidResponse)
                    return
                }
                self.groupDetailBody = contentBody
                self.groupMembers = contentBody.groupmembers ?? []
                self.groupDetailState = .success(response)
            }.store(in: &cancellables)
    }
    
    func searchGroupMembers(query: String) {
        guard !query.isEmpty else {
            self.groupDetailBody?.groupmembers = self.groupMembers  // reset if query empty
            return
        }
        
        self.groupDetailBody?.groupmembers = self.groupMembers.filter { trend in
            trend.username?.localizedCaseInsensitiveContains(query) == true
        }
    }
    

    func addGroupMemberAPI(groupId: Int, memberIds: String) {
        addMemberState = .loading
        self.groupServices.addGroupMemberAPI(groupId: groupId, memberIds: memberIds)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.addMemberState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.addMemberState = .success(response)
            }.store(in: &cancellables)
    }
    
    func removeMemberAPI(groupId: Int, userId: Int) {
        removeMemberState = .loading
        self.groupServices.removeGroupMemberAPI(groupId: groupId, userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.removeMemberState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                
                if let index = self.groupDetailBody?.groupmembers?.firstIndex(where: {$0.userID == userId}) {
                    self.groupDetailBody?.groupmembers?.remove(at: index)
                }
                if let index = self.groupMembers.firstIndex(where: {$0.userID == userId}) {
                    self.groupMembers.remove(at: index)
                }
                
                self.removeMemberState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func leaveGroupAPI(groupId: Int) {
        self.leaveGroupState = .loading
        self.groupServices.leaveGroupAPI(groupId: groupId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.leaveGroupState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.leaveGroupState = .success(response)
            }.store(in: &cancellables)
    }
    
    func deleteGroupAPI(groupId: Int) {
        self.deleteGroupState = .loading
        self.groupServices.deleteGroupAPI(groupId: groupId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.deleteGroupState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.deleteGroupState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func joinGroupAPI(groupId: Int) {
        self.joinGroupState = .loading
        self.groupServices.joinGroupAPI(groupId: groupId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.joinGroupState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.joinGroupState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func reqToJoinGroupAPI(groupId: Int) {
        self.reqToJoinGroupState = .loading
        self.groupServices.reqToJoinGroupAPI(groupId: groupId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.reqToJoinGroupState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                self.reqToJoinGroupState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func responseToGroupReqAPI(groupId: Int, userId: Int, action: Int) {
        self.respondeToGroupReqState = .loading
        self.groupServices.respondeGroupReqAPI(groupId: groupId, userId: userId, action: action)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.respondeToGroupReqState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                
                if let index = self.groupReqListBody.firstIndex(where: {$0.userID == userId}) {
                    self.groupReqListBody.remove(at: index)
                }
                self.respondeToGroupReqState = .success(response)
            }.store(in: &cancellables)
    }
    
    
    func groupReqListAPI(groupId: Int) {
        
        groupReqListState = .loading
        self.groupServices.groupReqListAPI(groupId: groupId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.groupReqListState = .failure(error)
                }
            } receiveValue: { [weak self] response in
                guard let self = self, let contentBody = response.body else {
                    self?.groupReqListState = .failure(.invalidResponse)
                    return
                }
                self.groupReqListBody = contentBody
                self.groupReqListState = .success(response)
            }.store(in: &cancellables)
    }
    
    func sendGroupPushAPI(userIds: String, groupId: String, message: String) {
        self.groupServices.sendGroupPushAPI(userIds: userIds, groupId: groupId, message: message)
            .sink(receiveCompletion: { _ in }, receiveValue: { _ in })
            .store(in: &cancellables)
    }
    
    private func validateAddGroup(image: UIImage, name: String, description: String, category: String, subCategory: String) -> NetworkError? {
        if image.isEqualToImage(image: UIImage(named: "placeholder (1)")!) {
            return .validationError(NSLocalizedString("Please select group image", comment: ""))
            
        } else if name.isEmpty {
            return .validationError(NSLocalizedString("Please enter group name", comment: ""))
           
        } else if !name.isAlphanumeric {
            return .validationError(NSLocalizedString("The group name must not contain special characters, umlauts, or spaces.", comment: ""))
           
        } else if description.isEmpty {
            return .validationError(NSLocalizedString("Please enter group description", comment: ""))
            
        } else if category.isEmpty {
            return .validationError(NSLocalizedString("Please enter group category", comment: ""))
            
        } else if subCategory.isEmpty {
            return .validationError(NSLocalizedString("Please enter group subCategory", comment: ""))
        }
        return nil
         
    }
    
    private func validateEditGroup(image: UIImage, name: String, description: String) -> NetworkError? {
        if image.isEqualToImage(image: UIImage(named: "placeholder (1)")!) {
            return .validationError(NSLocalizedString("Please select group image", comment: ""))
            
        } else if name.isEmpty {
            return .validationError(NSLocalizedString("Please enter group name", comment: ""))
           
        } else if !name.isAlphanumeric {
            return .validationError(NSLocalizedString("The group name must not contain special characters, umlauts, or spaces.", comment: ""))
           
        } else if description.isEmpty {
            return .validationError(NSLocalizedString("Please enter group description", comment: ""))
            
        }
        return nil
         
    }
    
    
}
