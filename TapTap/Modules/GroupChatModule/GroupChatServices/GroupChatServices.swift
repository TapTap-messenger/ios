//
//  GroupChatServices.swift
//  TapTap
//
//  Created by cqlm2 on 15/09/25.
//

import Foundation
import Combine
import UIKit
 
protocol GroupChatServicesProtocol {
    
    func getFriendList() -> AnyPublisher<FriendListModel, NetworkError>
    
    func getGroupDetail(groupId: Int,status: Int) -> AnyPublisher<GroupInfoModel, NetworkError>
    
    func createGroupAPI(image: UIImage, name: String, memberIds: String, description: String, groupType: Int, msgType: Int, saveContent: Int, category: String, subCategory: String) -> AnyPublisher<CreateGroupModel, NetworkError>
    
    func getGroupList(type: Int) -> AnyPublisher<GroupChatListModel, NetworkError>
    
    func editGroupAPI(groupId: Int, isPhotoUpdate: Bool, image: UIImage, name: String, description: String, groupType: Int, msgType: Int, saveContent: Int, sendMessage: Int, sendMedia: Int, addMember: Int,pinMessage: Int,messageInterval: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func addGroupMemberAPI(groupId: Int, memberIds: String) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func removeGroupMemberAPI(groupId: Int, userId: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func leaveGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func deleteGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func joinGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func reqToJoinGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func respondeGroupReqAPI(groupId: Int, userId: Int, action: Int) -> AnyPublisher<NewCommonModel, NetworkError>
    
    func groupReqListAPI(groupId: Int) -> AnyPublisher<GroupRequestsModel, NetworkError>
    
    func sendGroupPushAPI(userIds: String, groupId: String, message: String) -> AnyPublisher<NewCommonModel, NetworkError>
}

final class GroupChatServices : GroupChatServicesProtocol {
            
    private let networkService: NetworkServiceProtocol
    
    /// Initializes the service with a network layer. Defaults to a shared instance.
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
    
    
    func getFriendList() -> AnyPublisher<FriendListModel, NetworkError> {
        return networkService.request(endpoint: .friendList, method: .get, parameters: nil, urlAppendData: nil, headers: nil)
    }
    
    
    func getGroupDetail(groupId: Int, status: Int) -> AnyPublisher<GroupInfoModel, NetworkError> {
        let params = ["groupId": groupId,"status": status]
        return networkService.request(endpoint: .groupDetails, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func createGroupAPI(image: UIImage, name: String, memberIds: String, description: String, groupType: Int, msgType: Int, saveContent: Int, category: String, subCategory: String) -> AnyPublisher<CreateGroupModel, NetworkError> {
       
        var params : [String: Any] = ["name":name, "memberIds": memberIds, "description": description, "group_type":groupType, "temporary_message": msgType, "save_content": saveContent, "category": category, "subCategory": subCategory]
        let imageData = ImageData(image: image, fieldName: "image")
        params["image"] = imageData
        
        return networkService.request(endpoint: .createGroup, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    
    
    func editGroupAPI(groupId: Int, isPhotoUpdate: Bool, image: UIImage, name: String, description: String, groupType: Int, msgType: Int, saveContent: Int, sendMessage: Int, sendMedia: Int, addMember: Int,pinMessage: Int,messageInterval: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        
        var params : [String: Any] = ["groupId": groupId,"name": name,"description": description,"group_type": groupType,"temporary_message": msgType,"save_content": saveContent,"send_message": sendMessage,"send_media": sendMedia,"add_member": addMember,"pin_messages": pinMessage,"message_interval": messageInterval]
        
        if isPhotoUpdate {
            let imageData = ImageData(image: image, fieldName: "image")
            params["image"] = imageData
        }
        
        return networkService.request(endpoint: .editGroup, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    
    func addGroupMemberAPI(groupId: Int, memberIds: String) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params : [String: Any] = ["groupId": groupId,"memberIds": memberIds]
        return networkService.request(endpoint: .editGroup, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func removeGroupMemberAPI(groupId: Int, userId: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupId": groupId,"userId": userId]
        return networkService.request(endpoint: .removeMember, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    
    func getGroupList(type: Int) -> AnyPublisher<GroupChatListModel, NetworkError> {
        return networkService.request(endpoint: .groupListing, method: .get, parameters: ["type": type], urlAppendData: nil, headers: nil)
    }
    
    func leaveGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupId": groupId]
        return networkService.request(endpoint: .leaveGroup, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func deleteGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupId": groupId]
        return networkService.request(endpoint: .deleteGroup, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func joinGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupId": groupId]
        return networkService.request(endpoint: .joinGroup, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func reqToJoinGroupAPI(groupId: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupId": groupId]
        return networkService.request(endpoint: .joinGroupRequest, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func respondeGroupReqAPI(groupId: Int, userId: Int, action: Int) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["groupId": groupId,"userId":userId,"action":action]
        return networkService.request(endpoint: .respondGroupRequest, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func groupReqListAPI(groupId: Int) -> AnyPublisher<GroupRequestsModel, NetworkError> {
        let params = ["groupId": groupId]
        return networkService.request(endpoint: .groupRequests, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
    func sendGroupPushAPI(userIds: String, groupId: String, message: String) -> AnyPublisher<NewCommonModel, NetworkError> {
        let params = ["userIds": userIds, "groupId": groupId, "title": message]
        return networkService.request(endpoint: .sendGroupPush, method: .post, parameters: params, urlAppendData: nil, headers: nil)
    }
    
}
