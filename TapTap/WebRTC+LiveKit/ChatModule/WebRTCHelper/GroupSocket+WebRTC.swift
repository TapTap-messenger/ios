//
//  GroupSocket+WebRTC.swift
//  TapTap
//
//  Created by cqlm2 on 24/10/25.
//

import Foundation
import WebRTC

extension SocketIOManager {
    
    func joinGroupEmitter(groupId: String) {
        let deviceId = getOrCreateDeviceId()
        let params: parameter = ["groupId": groupId, "userId": String(Store.userDetails?.id ?? 0), "deviceId": deviceId, "rejoined": true]
        socket.emit(socketEmitters.joinGroup.instance, params)
    }
    
    func leaveGroupEmitter(groupId: String) {
        let deviceId = getOrCreateDeviceId()
        let params: parameter = ["groupId": groupId, "userId": String(Store.userDetails?.id ?? 0), "deviceId": deviceId]
        socket.emit(socketEmitters.leaveGroup.instance, params)
    }
    
    func sendOfferToGroupEmitter(groupId: String, targetUserId: String, targetDeviceId: String, offer: RTCSessionDescription) {
        let deviceId = getOrCreateDeviceId()
        let params: parameter = ["groupId": groupId, "fromUserId": String(Store.userDetails?.id ?? 0), "fromDeviceId": deviceId, "toUserId": targetUserId, "toDeviceId": targetDeviceId, "sdp": offer.sdp]
        socket.emit(socketEmitters.sendGroupOffer.instance, params)
    }
    
    func sendAnswerToGroupEmitter(groupId: String, targetUserId: String, targetDeviceId: String, answer: RTCSessionDescription) {
        let deviceId = getOrCreateDeviceId()
        let params: parameter = ["groupId": groupId, "fromUserId": String(Store.userDetails?.id ?? 0), "fromDeviceId": deviceId, "toUserId": targetUserId, "toDeviceId": targetDeviceId, "sdp": answer.sdp]
        socket.emit(socketEmitters.sendGroupAnswer.instance, params)
    }
    
    func sendIceToGroupEmitter(groupId: String, targetUserId: String, targetDeviceId: String, candidate: RTCIceCandidate) {
        let deviceId = getOrCreateDeviceId()
        let params: parameter = ["groupId": groupId,"fromUserId": String(Store.userDetails?.id ?? 0),"fromDeviceId": deviceId, "toUserId": targetUserId,"toDeviceId": targetDeviceId,"sdpMid": candidate.sdpMid ?? "","sdpMLineIndex": candidate.sdpMLineIndex,"sdp": candidate.sdp]
        socket.emit(socketEmitters.sendGroupCandidate.instance, params)
    }
    
    func leaveGroupCallEmitter(callId: String, userId: String) {
        let params = ["callId": callId, "userId": userId]
        socket.emit("leave_group_call", params)
    }
    
}


extension SocketIOManager {
    
    func groupMembersListener(onSuccess: @escaping(Result<GroupMembersResponse,Error>) -> Void) {
        socket.off(socketListeners.groupMembers.instance)
        socket.on(socketListeners.groupMembers.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(GroupMembersResponse.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("groupMembersListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func memberJoinedListener(onSuccess: @escaping(Result<GroupMembersJoinedResponse,Error>) -> Void) {
        socket.off(socketListeners.memberJoined.instance)
        socket.on(socketListeners.memberJoined.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(GroupMembersJoinedResponse.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("memberJoinedListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func memberLeftListener(onSuccess: @escaping(Result<GroupMembersLeftResponse,Error>) -> Void) {
        socket.off(socketListeners.memberLeft.instance)
        socket.on(socketListeners.memberLeft.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(GroupMembersLeftResponse.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("memberLeftListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func receiveGroupOfferListener(onSuccess: @escaping(Result<ReceiveGroupOfferResponse,Error>) -> Void) {
        socket.off(socketListeners.receiveGroupOffer.instance)
        socket.on(socketListeners.receiveGroupOffer.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(ReceiveGroupOfferResponse.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("receiveGroupOfferListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func receiveGroupAnswerListener(onSuccess: @escaping(Result<ReceiveGroupAnswerResponse,Error>) -> Void) {
        socket.off(socketListeners.receiveGroupAnswer.instance)
        socket.on(socketListeners.receiveGroupAnswer.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(ReceiveGroupAnswerResponse.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("receiveGroupAnswerListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func receiveGroupCandidateListener(onSuccess: @escaping(Result<ReceiveGroupCandidateResponse,Error>) -> Void) {
        socket.off(socketListeners.receiveGroupCandidate.instance)
        socket.on(socketListeners.receiveGroupCandidate.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(ReceiveGroupCandidateResponse.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("receiveGroupCandidateListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
}
