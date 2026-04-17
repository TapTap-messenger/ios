//
//  APIEndpoint.swift
//  ARABAH
//
//  Created by cqlm2 on 13/06/25.
//

import Foundation
/// Defines all API endpoints in the application
enum APIEndpoint {
    
    case getallposts
    case reportPost
    case uploadStory
    case storyListing
    case friendList
    case createGroup
    case groupDetails
    case groupListing
    case editGroup
    case removeMember
    case leaveGroup
    case deleteGroup
    case joinGroup
    case joinGroupRequest
    case respondGroupRequest
    case groupRequests
    case sendGroupPush
    case storeMailBox
    case listMailBox
    case deleteMailBox
    case getIceServer
    case groupCallStart
    case groupCallAccept
    case groupCallLeave
    case notificationOnOff
    case allowAddToGroup
    case oneToOneCallStart
    case oneToOneCallAccept
    case oneToOneCallReject
    case oneToOneCallLeave
    case oneToOneAddParticipant
    
    /// The base URL for all endpoints
    var apiURL: String {
        switch self {
        case .storeMailBox, .listMailBox, .deleteMailBox:
            return mailBoxUrl
        default:
            return baseURL
        }
       
    }
    
    /// The path component for each endpoint
    var path: String {
        switch self {
        case .getallposts: "getallposts"
        case .reportPost: "reportPost"
        case .uploadStory: "uploadStory"
        case .storyListing: "storyListing"
        case .friendList: "friendList"
        case .createGroup: "create-group"
        case .groupDetails: "group-detail"
        case .groupListing: "group-listing"
        case .editGroup: "edit-group"
        case .removeMember: "remove-member"
        case .leaveGroup: "leave-group"
        case .deleteGroup: "delete-Group"
        case .joinGroup: "join-group"
        case .joinGroupRequest: "join-group-request"
        case .respondGroupRequest: "respond-group-request"
        case .groupRequests: "group-requests"
        case .storeMailBox: "mailbox/store"
        case .listMailBox: "mailbox/list"
        case .sendGroupPush: "sendGroupPush"
        case .deleteMailBox: "mailbox/delete"
        case .getIceServer: "v1/x/session-meta"
        case .groupCallStart: "group-call/start"
        case .groupCallAccept: "group-call/accept"
        case .groupCallLeave:  "group-call/leave"
        case .notificationOnOff: "notification-on-off"
        case .allowAddToGroup: "allow-add-to-group"
        case .oneToOneCallStart: "one-to-one-call/start"
        case .oneToOneCallAccept: "one-to-one-call/accept"
        case .oneToOneCallReject: "one-to-one-call/reject"
        case .oneToOneCallLeave: "one-to-one-call/leave"
        case .oneToOneAddParticipant: "call/add-participants"
        }
    }
    
    /// Indicates whether the endpoint expects multipart form data
    var isMultipart: Bool {
        switch self {
        case .getallposts: return true
        case .reportPost: return true
        case .uploadStory: return true
        case .storyListing :  return false
        case .friendList: return false
        case .createGroup: return true
        case .groupDetails: return false
        case .groupListing: return false
        case .editGroup: return true
        case .removeMember: return true
        case .leaveGroup: return true
        case .deleteGroup: return true
        case .joinGroup: return true
        case .joinGroupRequest: return true
        case .groupRequests: return true
        case .respondGroupRequest: return true
        case .storeMailBox:  return false
        case .listMailBox: return false
        case .sendGroupPush: return true
        case .deleteMailBox: return false
        case .getIceServer: return false
        case .groupCallStart: return true
        case .groupCallAccept: return true
        case .groupCallLeave: return true
        case .notificationOnOff: return false
        case .allowAddToGroup: return false
        case .oneToOneCallStart: return true
        case .oneToOneCallAccept: return true
        case .oneToOneCallReject: return true
        case .oneToOneCallLeave: return true
        case .oneToOneAddParticipant: return true
        }
    }
    
    /// Full URL string for the endpoint
    var urlString: String {
        return apiURL + path
    }
}
