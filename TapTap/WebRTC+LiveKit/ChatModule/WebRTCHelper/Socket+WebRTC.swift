//
//  Socket+WebRTC.swift
//  TapTap
//
//  Created by cqlm2 on 24/09/25.
//

import Foundation
import WebRTC

//MARK: WebRTC chat socket emitters
extension SocketIOManager {
    
    // Send Offer To Signaling Emitter
    func sendOfferToSignalingEmitter(toUserId: String,sdp: String) {
        let params: parameter = ["fromUserId": String(Store.userDetails?.id ?? 0),"toUserId": (toUserId),"sdp":sdp]
        socket.emit(socketEmitters.sendOffer.instance, params)
    }
    
    // Send Answer To Signaling Emitter
    func sendAnswerToSignalingEmitter(toUserId: String,sdp: String) {
        let params: parameter = ["fromUserId": String(Store.userDetails?.id ?? 0),"toUserId": (toUserId),"sdp":sdp]
        socket.emit(socketEmitters.sendAnswer.instance, params)
    }
    
    // Join Room Emitter
    func joinRoomEmitter(roomId: String) {
        let params: parameter = ["roomId": roomId,"userId": String(Store.userDetails?.id ?? 0)]
        socket.emit(socketEmitters.joinRoom.instance, params)
    }
    
    //  Room HeartBeat Emitter
    func roomHeartBeatEmitter(roomId: String) {
        let params: parameter = ["roomId": roomId,"userId": String(Store.userDetails?.id ?? 0)]
        socket.emit(socketEmitters.roomHeartbeat.instance, params)
    }
    
    
    // Leave Room Emitter
    func leaveRoomEmitter(roomId: String) {
        let params: parameter = ["roomId": roomId,"userId": String(Store.userDetails?.id ?? 0)]
        socket.emit(socketEmitters.leaveRoom.instance, params)
    }
    
    func sendCandidateEmitter(toUserId: String,sdpMid: String,sdpMLineIndex: Int32,sdp: String) {
        let params: parameter = ["fromUserId": String(Store.userDetails?.id ?? 0),"toUserId":(toUserId),"sdpMid":sdpMid,"sdpMLineIndex":sdpMLineIndex,"sdp": sdp]
        socket.emit(socketEmitters.sendCandidate.instance, params)
    }
    
    
}


//MARK: WebRTC chat socket listeners
extension SocketIOManager {
    
    func receiveOfferListener(onSuccess:@escaping(Result<ReceiveOfferModel,Error>)->()) {
        socket.off(socketListeners.receiveOffer.instance)
        socket.on(socketListeners.receiveOffer.instance) { arrofAny , ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(ReceiveOfferModel.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("receiveOfferListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func receiveAnswerListener(onSuccess:@escaping(Result<ReceiveOfferModel,Error>)->()) {
        socket.off(socketListeners.receiveAnswer.instance)
        socket.on(socketListeners.receiveAnswer.instance) { arrofAny , ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(ReceiveOfferModel.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("receiveAnswerListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func roleAssignedListener(onSuccess:@escaping(Result<RoleAssignedModel,Error>)->()) {
        socket.off(socketListeners.roleAssigned.instance)
        socket.on(socketListeners.roleAssigned.instance) { arrofAny , ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(RoleAssignedModel.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("roleAssignedListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    
    func receiveCandidateListener(onSuccess:@escaping(Result<ReceiveCandidateModel,Error>)->()) {
        socket.off(socketListeners.receiveCandidate.instance)
        socket.on(socketListeners.receiveCandidate.instance) { arrofAny , ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(ReceiveCandidateModel.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("receiveCandidateListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }

    func userLeftListener(onSuccess: @escaping() -> ()) {
        socket.off(socketListeners.userLeft.instance)
        socket.on(socketListeners.userLeft.instance) { arrofAny , ack in
            onSuccess()
        }
    }
    
    func promoteInitiatorListener(onSuccess: @escaping(Result<PromoteInitiatorModel, Error>)->()) {
        socket.off(socketListeners.promoteInitiator.instance)
        socket.on(socketListeners.promoteInitiator.instance) { arrofAny , ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                let response = try JSONDecoder().decode(PromoteInitiatorModel.self, from: jsonData)
                onSuccess(.success(response))
            } catch {
                print("promoteInitiatorListener Error Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
}


struct RoleAssignedModel: Codable {
    var initiator: Bool?
    var roomId: String?
    var timestamp: String?
    var userId: String?

    enum CodingKeys: String, CodingKey {
        case initiator, roomId, timestamp, userId
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.initiator = try container.decodeIfPresent(Bool.self, forKey: .initiator)
        self.roomId = try container.decodeIfPresent(String.self, forKey: .roomId)
        self.timestamp = try container.decodeIfPresent(String.self, forKey: .timestamp)

        if let stringId = try? container.decodeIfPresent(String.self, forKey: .userId) {
            self.userId = stringId
        } else if let intId = try? container.decodeIfPresent(Int.self, forKey: .userId) {
            self.userId = String(intId)
        } else {
            self.userId = nil
        }
    }
}


struct PromoteInitiatorModel: Codable {
    
    var newInitiatorId: String?
    
    enum CodingKeys: String, CodingKey {
        case newInitiatorId
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        if let newInitiatorId = try? container.decodeIfPresent(String.self, forKey: .newInitiatorId) {
            self.newInitiatorId = newInitiatorId
        } else if let newInitiatorIdInt = try? container.decodeIfPresent(Int.self, forKey: .newInitiatorId) {
            self.newInitiatorId = String(newInitiatorIdInt)
        } else {
            self.newInitiatorId = nil
        }
    }
    
}

struct ReceiveOfferModel: Codable {
    var sdp: String?
}

struct ReceiveCandidateModel: Codable {
    var sdpMid: String?
    var sdp: String?
    var sdpMLineIndex: Int32?
    
    
}
