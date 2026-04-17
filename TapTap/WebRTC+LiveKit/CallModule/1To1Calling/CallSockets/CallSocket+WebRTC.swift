//
//  CallSocket+WebRTC.swift
//  TapTap
//
//  Created by cqlm2 on 09/12/25.
//

import Foundation
import WebRTC

//MARK: WebRTC Call Socket Emitters
extension SocketIOManager {
    
    // Call to user Emitter
    func callToUserWebRtcEmtr(callId: String, to: String, type: String) {
        let params: parameter = ["callId": callId, "from": String(Store.userDetails?.id ?? 0), "to": to, "type": type]
        socket.emit(socketEmitters.callToUserWebRtcCall.instance, params)
    }
    
    // Send Web Rtc offer Emitter
    func callSendOfferWebRtcEmtr(callId: String, to: String, offer: RTCSessionDescription) {
        let params: parameter = ["callId": callId, "from": String(Store.userDetails?.id ?? 0), "to": to, "sdp": offer.sdp, "type": offer.type.rawValue]
        socket.emit(socketEmitters.callSendOfferWebRtcCall.instance, params)
    }
    
    // Send Web Rtc answer Emitter
    func callSendAnswerWebRtcEmtr(callId: String, to: String, answer: RTCSessionDescription) {
       let params: parameter = ["callId": callId, "from": String(Store.userDetails?.id ?? 0), "to": to, "sdp": answer.sdp, "type": answer.type.rawValue]
        socket.emit(socketEmitters.callSendAnswerWebRtcCall.instance, params)
    }
    
    // Send Web Rtc candidate Emitter
    func callSendCandidateWebRtcEmtr(callId: String, to: String, candidate: RTCIceCandidate) {
        let params: parameter = ["callId": callId, "from": String(Store.userDetails?.id ?? 0), "to": to, "sdpMid": candidate.sdpMid ?? "", "sdpMLineIndex": candidate.sdpMLineIndex, "candidate": candidate.sdp]
        socket.emit(socketEmitters.sendCandidateWebRtcCall.instance, params)
    }
    
    // Call Status Web Rtc Emitter
    func callStatusWebRtcEmtr(callId: String, to: String, status: String) {
        let params: parameter = ["callId": callId, "from": String(Store.userDetails?.id ?? 0), "to": to, "status": status]
        socket.emit(socketEmitters.callStatusWebRtcCall.instance, params)
    }
    
}

//MARK: WebRTC Call Socket Listeners
extension SocketIOManager {
    
    func receiveOfferWebRtcListener(onSuccess: @escaping(Result<[String: Any], Error>) -> Void) {
        socket.off(socketListeners.receiveOfferWebRtcCall.instance)
        socket.on(socketListeners.receiveOfferWebRtcCall.instance) { arrofAny, ack in
            do {
                if let jsonObject = arrofAny[0] as? [String: Any] {
                    onSuccess(.success(jsonObject))
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [])
                    if let jsonDict = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                        onSuccess(.success(jsonDict))
                    } else {
                        let error = NSError(domain: "JSONParseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not parse JSON as dictionary"])
                        onSuccess(.failure(error))
                    }
                }
            } catch {
                print("receiveOfferWebRtcListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func receiveAnswerWebRtcListener(onSuccess: @escaping(Result<[String: Any], Error>) -> Void) {
        socket.off(socketListeners.receiveAnswerWebRtcCall.instance)
        socket.on(socketListeners.receiveAnswerWebRtcCall.instance) { arrofAny, ack in
            do {
                if let jsonObject = arrofAny[0] as? [String: Any] {
                    onSuccess(.success(jsonObject))
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [])
                    if let jsonDict = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                        onSuccess(.success(jsonDict))
                    } else {
                        let error = NSError(domain: "JSONParseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not parse JSON as dictionary"])
                        onSuccess(.failure(error))
                    }
                }
            } catch {
                print("receiveOfferWebRtcListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func receiveCandidateWebRtcListener(onSuccess: @escaping(Result<[String: Any], Error>) -> Void) {
        socket.off(socketListeners.receiveCandidateWebRtcCall.instance)
        socket.on(socketListeners.receiveCandidateWebRtcCall.instance) { arrofAny, ack in
            do {
                if let jsonObject = arrofAny[0] as? [String: Any] {
                    onSuccess(.success(jsonObject))
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [])
                    if let jsonDict = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                        onSuccess(.success(jsonDict))
                    } else {
                        let error = NSError(domain: "JSONParseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not parse JSON as dictionary"])
                        onSuccess(.failure(error))
                    }
                }
            } catch {
                print("receiveOfferWebRtcListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    func acceptRejectStatusWebRtcListener(onSuccess: @escaping(Result<[String: Any], Error>) -> Void) {
        socket.off(socketListeners.acceptRejectStatusWebRtcCall.instance)
        socket.on(socketListeners.acceptRejectStatusWebRtcCall.instance) { arrofAny, ack in
            do {
                if let jsonObject = arrofAny[0] as? [String: Any] {
                    onSuccess(.success(jsonObject))
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [])
                    if let jsonDict = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                        onSuccess(.success(jsonDict))
                    } else {
                        let error = NSError(domain: "JSONParseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not parse JSON as dictionary"])
                        onSuccess(.failure(error))
                    }
                }
            } catch {
                print("receiveOfferWebRtcListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
    
    func participantUpdateListener(onSuccess: @escaping(Result<ParticipantUpdate, Error>) -> Void) {
        socket.off(socketListeners.participantUpdate.instance)
        socket.on(socketListeners.participantUpdate.instance) { arrofAny, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                let listData = try JSONDecoder().decode(ParticipantUpdate.self, from: jsonData)
                onSuccess(.success(listData))
            } catch {
                print("participantUpdateListener Error \(error)")
                onSuccess(.failure(error))
            }
        }
    }
    
}
