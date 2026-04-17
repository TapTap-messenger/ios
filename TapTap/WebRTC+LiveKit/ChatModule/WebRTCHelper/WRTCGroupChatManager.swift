//
//  WRTCGroupChatManager.swift
//  TapTap
//
//  Created by cqlm2 on 24/10/25.
//

import Foundation
import WebRTC
import UIKit
import Sodium
import CryptoKit
import Clibsodium

public final class GroupWebRtcManager: NSObject {
    public static let shared = GroupWebRtcManager()
    private override init() { super.init() }
    
    // MARK: - Types
    public protocol MessageSendCallback: AnyObject {
        func onMessageSent(_ info: String)
        func onMessageFailed(_ json: String, reason: String)
    }
    
    public typealias FileReceivedCallback = (_ messageId: String, _ replyToId: String?, _ bytes: Data, _ messageType: Int, _ extensionStr: String?, _ fromUserId: String, _ toUserId: String,_ senderName: String,_ senderImage: String) -> Void
    public typealias JsonMessageCallback = (_ peerKey: String, _ json: [String: Any]) -> Void
    public typealias PeerConnectedCallback = (_ peerKey: String) -> Void
    
    // MARK: - Callbacks / Public API
    public weak var messageCallback: MessageSendCallback?
    public var onFileReceivedCallback: FileReceivedCallback?
    public var onJsonMessageCallback: JsonMessageCallback?
    public var onPeerConnectedCallback: PeerConnectedCallback?
    var dataChannelDelegates: [String: DataChannelDelegate] = [:]
    // Signaling callbacks (provided by owner)
    public var onIceCandidateCallback: ((_ targetUserId: String, _ targetDeviceId: String, _ candidate: RTCIceCandidate) -> Void)?
    public var onOfferCreatedCallback: ((_ targetUserId: String, _ targetDeviceId: String, _ sdp: RTCSessionDescription) -> Void)?
    public var onAnswerCreatedCallback: ((_ targetUserId: String, _ targetDeviceId: String, _ sdp: RTCSessionDescription) -> Void)?
    
    // MARK: - WebRTC core maps
    private var peerConnections = [String: RTCPeerConnection]()
    private var dataChannels = [String: RTCDataChannel]()
    private var peerConnectionDelegates: [String: PeerConnectionDelegate] = [:]
    // Per-peer outgoing queue
    private var outgoingQueues = [String: [Data]]()
    
    // Pending ICE candidates per peer
    private var pendingCandidates = [String: [RTCIceCandidate]]()
    
    // Map envId -> peerKey for ack handling/cleanup
    private var envIdToPeer = [Int64: String]()
    
    // MARK: - Environment
    private var factory: RTCPeerConnectionFactory?
    private var localUserId = ""
    private var localDeviceId = ""
    private var groupId = ""
    
    // Concurrency
    private let syncQueue = DispatchQueue(label: "com.taptap.groupwebrtc.sync", attributes: .concurrent)
    private let ioQueue = DispatchQueue(label: "com.taptap.groupwebrtc.io")
    
    // MARK: - Crypto & utils
    private let MAX_CHUNK_SIZE = 16 * 1024
    private let BUFFER_LOW_WATERMARK: Int64 = 64 * 1024
    
    // Monotonic message id
    private var lastSentMessageId: Int64 = 0
    private func nextMessageId() -> Int64 {
        return syncQueue.sync(flags: .barrier) {
            lastSentMessageId += 1
            return lastSentMessageId
        }
    }
    
    // Per-peer session IDs
    private var sessionIds = [String: String]() // peerKey -> sessionId
    
    // Replay protection
    // Old (device-only) tracking kept for compatibility; now superseded by per-session map below.
    private var lastReceivedByDevice = [String: Int64]()
    // New: track last seen per (senderDeviceId|sessionId)
    private var lastReceivedByDeviceSession = [String: Int64]()
    
    // New: robust dedupe caches
    // Seen content IDs per group (text: inner["id"], media: inner["fileId"])
    private var seenContentIdsByGroup = [String: LRUSet<String>]() // groupId -> LRUSet of contentIds
    // Recent envelope IDs per sender device (session-agnostic)
    private var recentEnvIdsBySender = [String: LRUSet<Int64>]() // senderDeviceId -> LRUSet of env message ids
    // LRU capacities
    private let seenContentCapacity = 5000
    private let recentEnvCapacity = 1000
    
    private var receivedEnvelopeSet = Set<String>()
    private let envelopeSetQueue = DispatchQueue(label: "com.app.receivedEnvelopeSet.queue")
    
    // Incoming chunk reassembly
    private var incomingChunks = [String: [Data?]]()
    private var incomingChunksCount = [String: Int]()
    private struct ChunkMeta { let messageType: Int; let extensionStr: String?; let totalChunks: Int; let fromUserId: String; let toUserId: String; let messageId: String?; let replyToId: String?; let senderImage: String; let senderName: String }
    private var incomingChunksMeta = [String: ChunkMeta]()
    
    // Env parsing helpers
    private func deviceId() -> String {
        return UIDevice.current.identifierForVendor?.uuidString ?? "ios"
    }
    
    private var sodiumKey: Bytes?
    private let sodium = Sodium()
    private var encryptionKey: SymmetricKey?
    
    func deriveKey(from roomId: String) {
        let digest = SHA256.hash(data: Data(roomId.utf8))
        sodiumKey = Array(digest)
    }
    
    // MARK: - Encryption Methods
    func encryptMessage(_ data: Data) throws -> Data {
        guard let key = sodiumKey else {
            throw NSError(domain: "EncryptionError", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Encryption key not set"])
        }
        
        
        // Encrypt with nonce
        guard let (cipher, nonce) = sodium.aead.xchacha20poly1305ietf.encrypt(message: [UInt8](data),
                                                                              secretKey: key,
                                                                              additionalData: nil) else {
            throw NSError(domain: "EncryptionError", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "Encryption failed"])
        }
        
        // Prepend nonce to ciphertext
        return Data(nonce + cipher)
    }
    
    func decryptMessage(_ data: Data) throws -> Data {
        guard let key = sodiumKey else {
            throw NSError(domain: "EncryptionError", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Encryption key not set"])
        }
        
        guard let(decryptMessage) = sodium.aead.xchacha20poly1305ietf.decrypt(nonceAndAuthenticatedCipherText: [UInt8](data), secretKey: key) else {
            throw NSError(domain: "EncryptionError", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "Encryption failed"])
        }
        return Data(decryptMessage)
        
    }
    
    // MARK: - Initialization
    public func initFactory(groupId: String, myUserId: String, myDeviceId: String,
                            onOffer: @escaping (String, String, RTCSessionDescription) -> Void,
                            onAnswer: @escaping (String, String, RTCSessionDescription) -> Void,
                            onIce: @escaping (String, String, RTCIceCandidate) -> Void,
                            onMessage: @escaping (String, [String: Any]) -> Void) {
        self.deriveKey(from: groupId)
        self.groupId = groupId
        self.localUserId = myUserId
        self.localDeviceId = myDeviceId
        self.onOfferCreatedCallback = { u,d,sdp in onOffer(u,d,sdp) }
        self.onAnswerCreatedCallback = { u,d,sdp in onAnswer(u,d,sdp) }
        self.onIceCandidateCallback = { u,d,cand in onIce(u,d,cand) }
        self.onJsonMessageCallback = { peer, json in onMessage(peer,json) }
        
        if factory == nil {
            RTCPeerConnectionFactory.initialize()
            let encoderFactory = RTCDefaultVideoEncoderFactory()
            let decoderFactory = RTCDefaultVideoDecoderFactory()
            factory = RTCPeerConnectionFactory(encoderFactory: encoderFactory, decoderFactory: decoderFactory)
        }
    }
    
    // MARK: - Peer creation / management
    public func isInitiatorForPair(myUserId: String, myDeviceId: String, otherUserId: String, otherDeviceId: String) -> Bool {
        let myKey = "\(myUserId)_\(myDeviceId)"
        let otherKey = "\(otherUserId)_\(otherDeviceId)"
        return myKey < otherKey
    }
    
    public func hasPeer(targetUserId: String, targetDeviceId: String) -> Bool {
        let key = "\(targetUserId)_\(targetDeviceId)"
        return syncQueue.sync { peerConnections[key] != nil }
    }
    
    public func createPeerConnection(targetUserId: String, targetDeviceId: String, isInitiator: Bool) {
        let peerKey = "\(targetUserId)_\(targetDeviceId)"
        syncQueue.async(flags: .barrier) {
            if self.peerConnections[peerKey] != nil {
                return
            }
            
            let config = RTCConfiguration()
            
            // Google   STUN
            let iceServer1 = RTCIceServer(urlStrings: ["stun:stun.l.google.com:19302"])
            //TURN (UDP/TCP)
            let iceServer2 = RTCIceServer(urlStrings: ["turn:relay1.expressturn.com:3478?transport=udp"],username: "000000002075263088",credential: "xmPWoh9xsxIWAd5eyLksm70GT7M=")
            // TURNS (TLS/443)
            let iceServer3 = RTCIceServer(urlStrings: ["turns:relay1.expressturn.com:5349?transport=tcp"],username: "000000002075263088",credential: "xmPWoh9xsxIWAd5eyLksm70GT7M=")
            
            
            config.iceServers = [iceServer1,iceServer2,iceServer3]
            config.tcpCandidatePolicy = .enabled
            config.continualGatheringPolicy = .gatherContinually
            config.iceTransportPolicy = .all
            
            let constraints = RTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: nil)
            
            let pc = self.factory?.peerConnection(with: config, constraints: constraints, delegate: nil)
            
            guard let pcUnwrapped = pc else { return }
            
            // Add observer via delegate wrapper
            let delegate = PeerConnectionDelegate(manager: self, peerKey: peerKey)
            pcUnwrapped.delegate = delegate
            self.peerConnectionDelegates[peerKey] = delegate
            
            self.peerConnections[peerKey] = pcUnwrapped
            self.outgoingQueues[peerKey] = self.outgoingQueues[peerKey] ?? []
            
            if isInitiator {
                let config = RTCDataChannelConfiguration()
                config.isOrdered = true
                config.maxRetransmits = 3
                if let dc = pcUnwrapped.dataChannel(forLabel: "chat_\(peerKey)", configuration: config) {
                    self.dataChannels[peerKey] = dc
                    self.sessionIds[peerKey] = UUID().uuidString
                    let dcDelegate = DataChannelDelegate(manager: self, peerKey: peerKey)
                    dc.delegate = dcDelegate
                    self.dataChannelDelegates[peerKey] = dcDelegate
                    self.createOffer(peerKey: peerKey, pc: pcUnwrapped)
                }
            }
        }
    }
    
    
    
    // MARK: - Observers / Delegates
    private class PeerConnectionDelegate: NSObject, RTCPeerConnectionDelegate {
        weak var manager: GroupWebRtcManager?
        let peerKey: String
        init(manager: GroupWebRtcManager, peerKey: String) { self.manager = manager; self.peerKey = peerKey }
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didChange stateChanged: RTCSignalingState) {}
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didAdd stream: RTCMediaStream) {}
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didRemove stream: RTCMediaStream) {}
        
        func peerConnectionShouldNegotiate(_ peerConnection: RTCPeerConnection) {}
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCPeerConnectionState) {
            if newState == .connected {
                manager?.onPeerConnectedCallback?(peerKey)
                manager?.flushQueueIfNeeded(peerKey: peerKey)
            }
        }
        func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceConnectionState) {
            print("🧊 ICE[\(peerKey)] =", newState.rawValue)

        }
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceGatheringState) {}
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didGenerate candidate: RTCIceCandidate) {
            let parts = peerKey.split(separator: "_")
            guard let uid = parts.first.map(String.init) else { return }
            let did = parts.dropFirst().joined(separator: "_")
            manager?.onIceCandidateCallback?(uid, did, candidate)
        }
        func peerConnection(_ peerConnection: RTCPeerConnection, didRemove candidates: [RTCIceCandidate]) {}
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didOpen dataChannel: RTCDataChannel) {
            
            manager?.dataChannels[peerKey] = dataChannel
            manager?.sessionIds[peerKey] = UUID().uuidString
            manager?.outgoingQueues[peerKey] = manager?.outgoingQueues[peerKey] ?? []
            
            let delegate = DataChannelDelegate(manager: manager!, peerKey: peerKey)
            manager?.dataChannelDelegates[peerKey] = delegate // 🔒 keep strong reference
            dataChannel.delegate = delegate
        }
        
        func peerConnection(_ peerConnection: RTCPeerConnection, didStartReceivingOn transceiver: RTCRtpTransceiver) {}
    }
    
    class DataChannelDelegate: NSObject, RTCDataChannelDelegate {
        
        weak var manager: GroupWebRtcManager?
        let peerKey: String
        init(manager: GroupWebRtcManager, peerKey: String) { self.manager = manager; self.peerKey = peerKey }
        
        func dataChannelDidChangeState(_ dataChannel: RTCDataChannel) {
            if dataChannel.readyState == .open { manager?.flushQueueIfNeeded(peerKey: peerKey) }
        }
        
        func dataChannel(_ dataChannel: RTCDataChannel, didReceiveMessageWith buffer: RTCDataBuffer) {
            let data = buffer.data
            if let jsonStr = String(data: data, encoding: .utf8), let jsonData = jsonStr.data(using: .utf8) {
                do {
                    if let obj = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                        
                        manager?.handleIncomingEnvelope(peerKey: peerKey, envJson: obj)
                    } else {
                        print("didReceiveMessageWith error 2")
                    }
                } catch {
                    print(" parse msg: \(error.localizedDescription)")
                }
            } else {
                print("didReceiveMessageWith error 1")
            }
        }
    }
    
    // MARK: - Offer / Answer
    public func createOffer(peerKey: String, pc: RTCPeerConnection) {
        let constraints = RTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: nil)
        pc.offer(for: constraints) { [weak self] sdp, error in
            guard let sdp = sdp, error == nil else { print("createOffer fail: \(error?.localizedDescription ?? "")"); return }
            
            pc.setLocalDescription(sdp) { err in
                if let err = err { print("setLocalDescription error: \(err.localizedDescription)"); return }
                let parts = peerKey.split(separator: "_")
                let uid = parts.first.map(String.init) ?? ""
                let did = parts.dropFirst().joined(separator: "_")
                self?.onOfferCreatedCallback?(uid, did, sdp)
            }
        }
    }
    
    public func createAnswer(peerKey: String) {
        guard let pc = syncQueue.sync(execute: { peerConnections[peerKey] }) else { return }
        let constraints = RTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: nil)
        pc.answer(for: constraints) { [weak self] sdp, error in
            guard let sdp = sdp, error == nil else { print("createAnswer fail: \(error?.localizedDescription ?? "")"); return }
            pc.setLocalDescription(sdp) { err in
                if let err = err { print("setLocalDescription error: \(err.localizedDescription)"); return }
                let parts = peerKey.split(separator: "_")
                let uid = parts.first.map(String.init) ?? ""
                let did = parts.dropFirst().joined(separator: "_")
                self?.onAnswerCreatedCallback?(uid, did, sdp)
            }
        }
    }
    
    // MARK: - Remote description / ICE
    public func setRemoteDescription(targetUserId: String, targetDeviceId: String, sdp: String, type: String) {
        let key = "\(targetUserId)_\(targetDeviceId)"
        var pc = syncQueue.sync { peerConnections[key] }
        if pc == nil {
            
            createPeerConnection(targetUserId: targetUserId, targetDeviceId: targetDeviceId, isInitiator: false)
            pc = syncQueue.sync { peerConnections[key] }
        }
        guard let pcUnwrapped = pc else { return }
        let sdpType: RTCSdpType = (type == "offer") ? .offer : .answer
        let desc = RTCSessionDescription(type: sdpType, sdp: sdp)
        pcUnwrapped.setRemoteDescription(desc) { [weak self] err in
            if let err = err { print("setRemoteDescription failed: \(err.localizedDescription)"); return }
            
            if let pending = self?.pendingCandidates[key], pending.count > 0 {
                pending.forEach { pcUnwrapped.add($0) }
                self?.pendingCandidates.removeValue(forKey: key)
            }
            if desc.type == .offer { self?.createAnswer(peerKey: key) }
        }
    }
    
    public func addIceCandidate(targetUserId: String, targetDeviceId: String, candidate: RTCIceCandidate) {
        let key = "\(targetUserId)_\(targetDeviceId)"
        if let pc = syncQueue.sync(execute: { peerConnections[key] }), pc.remoteDescription != nil {
            pc.add(candidate)
        } else {
            
            var list = pendingCandidates[key] ?? []
            list.append(candidate)
            pendingCandidates[key] = list
        }
    }
    
    // MARK: - Envelope handling
    private func handleIncomingEnvelope(peerKey: String, envJson: [String: Any]) {
        ioQueue.async {
            do {
                let conversationId = envJson["conversationId"] as? String ?? ""
                let senderDeviceId = envJson["senderDeviceId"] as? String ?? ""
                let envMessageId = (envJson["messageId"] as? NSNumber)?.int64Value ?? -1
                let incomingSessionId = envJson["sessionId"] as? String ?? ""
                let isAck = envJson["isAck"] as? Bool ?? false
                let ackFor = (envJson["ackForMessageId"] as? NSNumber)?.int64Value
                let payload = envJson["payload"] as? String ?? ""
                
                // Drop exact envelope replays regardless of session (small LRU per sender)
                
                let envelopeKey = "\(senderDeviceId)-\(envMessageId)"
                
                let isDuplicate = self.envelopeSetQueue.sync {
                    if self.receivedEnvelopeSet.contains(envelopeKey) {
                        return true
                    } else {
                        self.receivedEnvelopeSet.insert(envelopeKey)
                        return false
                    }
                }
                
                if isDuplicate {
                    print("drop duplicate EXACT from=\(senderDeviceId) id=\(envMessageId)")
                    return
                }
                
                if isAck, let ackFor = ackFor, ackFor != -1 {
                    if let originPeerKey = self.envIdToPeer[ackFor] {
                        let ackInfo = "ack:\(ackFor):from:\(peerKey)"
                        self.messageCallback?.onMessageSent(ackInfo)
                        self.envIdToPeer.removeValue(forKey: ackFor)
                        self.flushQueueIfNeeded(peerKey: originPeerKey)
                    }
                    return
                }
                
                // Always ACK back to sender
                self.sendAckToPeer(peerKey: peerKey, conversationId: conversationId, forId: envMessageId)
                
                // Duplicate filter (per device + session). Drop only exact duplicates; allow slight reordering.
                let sessionKey = "\(senderDeviceId)|\(incomingSessionId)"
                let lastSeen = self.lastReceivedByDeviceSession[sessionKey] ?? 0
                if envMessageId == lastSeen {
                    print("drop duplicate from=\(senderDeviceId) session=\(incomingSessionId) id=\(envMessageId) last=\(lastSeen)")
                    return
                } else if envMessageId > lastSeen {
                    self.lastReceivedByDeviceSession[sessionKey] = envMessageId
                } else {
                    // envMessageId < lastSeen -> accept but do not move the watermark
                    print("accept out-of-order from=\(senderDeviceId) session=\(incomingSessionId) id=\(envMessageId) last=\(lastSeen)")
                }
                
                // Decrypt payload
                guard let encryptedData = Data(base64Encoded: payload) else { return }
                let decryptedData = try self.decryptMessage(encryptedData)
                guard let plainJsonObj = try JSONSerialization.jsonObject(with: decryptedData, options: []) as? [String: Any] else { return }
                
                let isChunk = (plainJsonObj["isChunk"] as? Int) == 1
                
                
                if !isChunk {
                    let contentId = plainJsonObj["id"] as? String
                    if let gid = plainJsonObj["groupId"] as? String ?? Optional(self.groupId),
                       let cid = contentId, !cid.isEmpty {
                        let contentLRU = self.getOrCreateContentLRU(for: gid)
                        if contentLRU.contains(cid) {
                            print("drop duplicate content for group=\(gid) contentId=\(cid)")
                            return
                        } else {
                            contentLRU.insert(cid)
                        }
                    }
                }
                
                if isChunk {
                    let fileId = plainJsonObj["fileId"] as? String ?? ""
                    let chunkIndex = plainJsonObj["chunkIndex"] as? Int ?? 0
                    let totalChunks = plainJsonObj["totalChunks"] as? Int ?? 0
                    let messageType = plainJsonObj["messageType"] as? Int ?? 0
                    let extensionStr = plainJsonObj["extension"] as? String
                    let senderName = plainJsonObj["senderName"] as? String ?? ""
                    let senderImage = plainJsonObj["senderImage"] as? String ?? ""
                    let fromUserId = plainJsonObj["senderId"] as? String ?? ""
                    let toUserId = plainJsonObj["receiverId"] as? String ?? ""
                    let msgId = plainJsonObj["id"] as? String
                    let replyToId = plainJsonObj["replyToId"] as? String
                    let chunkBase64 = plainJsonObj["message"] as? String ?? ""
                    guard let chunkBytes = Data(base64Encoded: chunkBase64) else { return }
                    let compositeKey = "\(fileId)|\(senderDeviceId)"
                    self.handleIncomingChunkBinary(compositeKey: compositeKey, fileId: fileId, chunkIndex: chunkIndex, totalChunks: totalChunks, chunkBytes: chunkBytes, messageType: messageType, extensionStr: extensionStr, fromUserId: fromUserId, toUserId: toUserId, messageId: msgId, replyToId: replyToId, senderName: senderName, senderImage: senderImage)
                } else {
                    self.onJsonMessageCallback?(peerKey, plainJsonObj)
                }
                
            } catch {
                print(" handleIncomingEnvelope failed: \(error.localizedDescription)")
            }
        }
    }
    
    private func sendAckToPeer(peerKey: String, conversationId: String, forId: Int64) {
        ioQueue.async {
            do {
                let envId = self.nextMessageId()
                var env: [String: Any] = [:]
                env["conversationId"] = conversationId
                env["senderDeviceId"] = self.deviceId()
                env["messageId"] = envId
                env["sessionId"] = self.sessionIds[peerKey] ?? UUID().uuidString
                env["timestamp"] = Double(Date().timeIntervalSince1970)
                env["payload"] = ""
                env["isAck"] = true
                env["ackForMessageId"] = forId
                
                let data = try JSONSerialization.data(withJSONObject: env, options: [])
                self.sendJsonToPeer(peerKey: peerKey, bytes: data)
            } catch {
                print(" sendAckToPeer failed: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Chunk reassembly
    private func handleIncomingChunkBinary(compositeKey: String, fileId: String, chunkIndex: Int, totalChunks: Int, chunkBytes: Data, messageType: Int, extensionStr: String?, fromUserId: String, toUserId: String, messageId: String?, replyToId: String?,senderName: String, senderImage: String) {
        syncQueue.async(flags: .barrier) {
            if self.incomingChunks[compositeKey] == nil {
                self.incomingChunks[compositeKey] = Array(repeating: nil, count: totalChunks)
                self.incomingChunksCount[compositeKey] = 0
                self.incomingChunksMeta[compositeKey] = ChunkMeta(messageType: messageType, extensionStr: extensionStr, totalChunks: totalChunks, fromUserId: fromUserId, toUserId: toUserId, messageId: messageId, replyToId: replyToId, senderImage: senderImage, senderName: senderName)
            }
            guard var slots = self.incomingChunks[compositeKey] else { return }
            if chunkIndex < 0 || chunkIndex >= slots.count { print("Invalid chunk index \(chunkIndex) for \(compositeKey)"); return }
            if slots[chunkIndex] == nil {
                slots[chunkIndex] = chunkBytes
                self.incomingChunks[compositeKey] = slots
                self.incomingChunksCount[compositeKey] = (self.incomingChunksCount[compositeKey] ?? 0) + 1
            }
            let received = self.incomingChunksCount[compositeKey] ?? 0
            if received == totalChunks {
                var assembled = Data()
                for part in self.incomingChunks[compositeKey]!.compactMap({ $0 }) { assembled.append(part) }
                guard let meta = self.incomingChunksMeta[compositeKey] else { return }
                self.incomingChunks.removeValue(forKey: compositeKey)
                self.incomingChunksCount.removeValue(forKey: compositeKey)
                self.incomingChunksMeta.removeValue(forKey: compositeKey)
                let finalMessageId = (meta.messageId?.isEmpty == false) ? meta.messageId! : fileId
                self.onFileReceivedCallback?(finalMessageId, meta.replyToId, assembled, meta.messageType, meta.extensionStr, meta.fromUserId, meta.toUserId, meta.senderName, meta.senderImage)
            }
        }
    }
    
    // MARK: - Send APIs
    
    public func sendMessageBroadcast(innerJson: [String: Any]) -> [String: Int64] {
        var results = [String: Int64]()
     
        ioQueue.async {
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
                let encryptedData = try self.encryptMessage(jsonData)
                let encryptedB64 = encryptedData.base64EncodedString()
     
                for (peerKey, _) in self.dataChannels {
     
                    // Skip self
                    if peerKey.contains(self.localUserId) && peerKey.contains(self.localDeviceId) {
                        continue
                    }
     
                    // ⭐ FIX — stable sessionId per peer
                    var sessionId = self.sessionIds[peerKey]
                    if sessionId == nil {
                        sessionId = UUID().uuidString
                        self.sessionIds[peerKey] = sessionId!      // MUST store it
                    }
     
                    let envMsgId = self.nextMessageId()
     
                    let env: [String: Any] = [
                        "conversationId": self.groupId,
                        "senderDeviceId": self.deviceId(),
                        "messageId": envMsgId,
                        "sessionId": sessionId!,
                        "timestamp": Date().timeIntervalSince1970,
                        "payload": encryptedB64,
                        "isAck": false,
                        "ackForMessageId": NSNull()
                    ]
     
                    let bytes = try JSONSerialization.data(withJSONObject: env, options: [])
                    self.envIdToPeer[envMsgId] = peerKey
                    results[peerKey] = envMsgId
     
                    self.sendJsonToPeer(peerKey: peerKey, bytes: bytes)
                }
     
            } catch {
                print("❌ sendMessageBroadcast failed: \(error.localizedDescription)")
            }
        }
     
        return results
    }
    
//    public func sendMessageBroadcast(innerJson: [String: Any]) -> [String: Int64] {
//        var results = [String: Int64]()
//        ioQueue.async {
//            do {
//                let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
//                let encryptedData = try self.encryptMessage(jsonData)
//                
//                for (peerKey, _) in self.dataChannels {
//                    if peerKey.contains(self.localUserId) && peerKey.contains(self.localDeviceId) { continue }
//                    let envMsgId = self.nextMessageId()
//                    var env: [String: Any] = [:]
//                    env["conversationId"] = self.groupId
//                    env["senderDeviceId"] = self.deviceId()
//                    env["messageId"] = envMsgId
//                    env["sessionId"] = self.sessionIds[peerKey] ?? UUID().uuidString
//                    env["timestamp"] = Double(Date().timeIntervalSince1970)
//                    env["payload"] = encryptedData.base64EncodedString()
//                    env["isAck"] = false
//                    env["ackForMessageId"] = NSNull()
//                    
//                    let bytes = try JSONSerialization.data(withJSONObject: env, options: [])
//                    self.envIdToPeer[envMsgId] = peerKey
//                    results[peerKey] = envMsgId
//                    self.sendJsonToPeer(peerKey: peerKey, bytes: bytes)
//                    print("[Group→\(peerKey)] Sent envelope id=\(envMsgId)")
//                }
//            } catch {
//                print("SendMessageBroadcast failed: \(error.localizedDescription)")
//            }
//        }
//        return results
//    }
    
    public func sendControlBroadcast(innerJson: [String: Any]) -> [String: Int64] {
        var results = [String: Int64]()
        ioQueue.async {
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
                let encryptedData = try self.encryptMessage(jsonData)
                
                for (peerKey, _) in self.dataChannels {
                    if peerKey.contains(self.localUserId) && peerKey.contains(self.localDeviceId) { continue }
                    let envMsgId = self.nextMessageId()
                    var env: [String: Any] = [:]
                    env["conversationId"] = self.groupId
                    env["senderDeviceId"] = self.deviceId()
                    env["messageId"] = envMsgId
                    env["sessionId"] = self.sessionIds[peerKey] ?? UUID().uuidString
                    env["timestamp"] = Double(Date().timeIntervalSince1970)
                    env["payload"] = encryptedData.base64EncodedString()
                    env["isAck"] = false
                    env["ackForMessageId"] = NSNull()
                    
                    let bytes = try JSONSerialization.data(withJSONObject: env, options: [])
                    self.envIdToPeer[envMsgId] = peerKey
                    results[peerKey] = envMsgId
                    self.sendJsonToPeer(peerKey: peerKey, bytes: bytes)
                }
            } catch {
                print("SendMessageBroadcast failed: \(error.localizedDescription)")
            }
        }
        return results
    }
     func sendFileBroadcast(msg: GroupChatMessageModel, fileBytes: Data, extensionStr: String?) -> [String: [Int64]] {
     
        var results = [String: [Int64]]()
     
        ioQueue.async {
            do {
                let totalChunks = Int(ceil(Double(fileBytes.count) / Double(self.MAX_CHUNK_SIZE)))
                let fileId = msg.id    // Use stable identifier 
     
                for (peerKey, _) in self.dataChannels {
     
                    // Skip sending to self
                    if peerKey.contains(self.localUserId) && peerKey.contains(self.localDeviceId) {
                        continue
                    }
     
                    var envIdsForPeer = [Int64]()
     
                    // FIX — stable session per peer
                    var sessionId = self.sessionIds[peerKey]
                    if sessionId == nil {
                        sessionId = UUID().uuidString
                        self.sessionIds[peerKey] = sessionId!   // MUST save it
                    }
     
                    // FIX — offset reset per peer
                    var offset = 0
     
                    for index in 0..<totalChunks {
     
                        let end = min(offset + self.MAX_CHUNK_SIZE, fileBytes.count)
                        let chunk = fileBytes.subdata(in: offset..<end)
                        let chunkBase64 = chunk.base64EncodedString()
     
                        let inner: [String: Any] = [
                            "id": msg.id,
                            "groupId": msg.groupId,
                            "senderId": msg.senderId,
                            "senderName": msg.senderName,
                            "senderImage": msg.senderImage,
                            "receiverId": msg.receiverId,
                            "messageType": msg.messageType,
                            "message": chunkBase64,
                            "extension": extensionStr ?? "",
                            "isForword": 0,
                            "isChunk": 1,
                            "fileId": fileId,
                            "chunkIndex": index,
                            "totalChunks": totalChunks,
                            "timestamp": msg.timestamp,
                            "replyToId": msg.replyToId
                        ]
     
                        let jsonData = try JSONSerialization.data(withJSONObject: inner, options: [])
                        let encryptedData = try self.encryptMessage(jsonData)
                        let encryptedB64 = encryptedData.base64EncodedString()
     
                        let envMsgId = self.nextMessageId()
     
                        let env: [String: Any] = [
                            "conversationId": self.groupId,
                            "senderDeviceId": self.deviceId(),
                            "messageId": envMsgId,
                            "sessionId": sessionId!,
                            "timestamp": Date().timeIntervalSince1970,
                            "payload": encryptedB64,
                            "isAck": false,
                            "ackForMessageId": NSNull()
                        ]
     
                        let bytes = try JSONSerialization.data(withJSONObject: env, options: [])
                        self.envIdToPeer[envMsgId] = peerKey
                        envIdsForPeer.append(envMsgId)
     
                        self.sendJsonToPeer(peerKey: peerKey, bytes: bytes)
     
                        offset = end
                    }
     
                    results[peerKey] = envIdsForPeer
                }
     
            } catch {
                print("❌ sendFileBroadcast failed: \(error.localizedDescription)")
            }
        }
     
        return results
    }
     
    
//    func sendFileBroadcast(msg: GroupChatMessageModel, fileBytes: Data, extensionStr: String?) -> [String: [Int64]] {
//        var results = [String: [Int64]]()
//        ioQueue.async {
//            do {
//                let totalChunks = Int(ceil(Double(fileBytes.count) / Double(self.MAX_CHUNK_SIZE)))
//                // Use stable fileId tied to the logical message id to prevent duplicates on retry
//                let fileId = msg.id
//                
//                for (peerKey, _) in self.dataChannels {
//                    if peerKey.contains(self.localUserId) && peerKey.contains(self.localDeviceId) { continue }
//                    var envIdsForPeer = [Int64]()
//                    var offset = 0
//                    for index in 0..<totalChunks {
//                        let end = min(offset + self.MAX_CHUNK_SIZE, fileBytes.count)
//                        let chunk = fileBytes.subdata(in: offset..<end)
//                        let chunkBase64 = chunk.base64EncodedString()
//                        
//                        var inner: [String: Any] = [:]
//                        inner["id"] = msg.id
//                        inner["groupId"] = msg.groupId
//                        inner["senderId"] = msg.senderId
//                        inner["senderName"] = msg.senderName
//                        inner["senderImage"] = msg.senderImage
//                        inner["receiverId"] = msg.receiverId
//                        inner["messageType"] = msg.messageType
//                        inner["message"] = chunkBase64
//                        inner["extension"] = extensionStr ?? ""
//                        inner["isForword"] = 0
//                        inner["isChunk"] = 1
//                        inner["fileId"] = fileId
//                        inner["chunkIndex"] = index
//                        inner["totalChunks"] = totalChunks
//                        inner["timestamp"] = msg.timestamp
//                        inner["replyToId"] = msg.replyToId
//                        
//                        let jsonData = try JSONSerialization.data(withJSONObject: inner, options: [])
//                        let encryptedData = try self.encryptMessage(jsonData)
//                        let encryptedBase64 = encryptedData.base64EncodedString()
//                        let envMsgId = self.nextMessageId()
//                        var env: [String: Any] = [:]
//                        env["conversationId"] = self.groupId
//                        env["senderDeviceId"] = self.deviceId()
//                        env["messageId"] = envMsgId
//                        env["sessionId"] = self.sessionIds[peerKey] ?? UUID().uuidString
//                        env["timestamp"] = Double(Date().timeIntervalSince1970)
//                        env["payload"] = encryptedBase64
//                        env["isAck"] = false
//                        env["ackForMessageId"] = NSNull()
//                        
//                        let bytes = try JSONSerialization.data(withJSONObject: env, options: [])
//                        self.envIdToPeer[envMsgId] = peerKey
//                        envIdsForPeer.append(envMsgId)
//                        self.sendJsonToPeer(peerKey: peerKey, bytes: bytes)
//                        
//                        offset = end
//                    }
//                    results[peerKey] = envIdsForPeer
//                }
//            } catch {
//                print(" sendFileBroadcast failed: \(error.localizedDescription)")
//            }
//        }
//        return results
//    }
    
    // MARK: - Low-level send
    private func sendJsonToPeer(peerKey: String, bytes: Data) {
        syncQueue.async(flags: .barrier) {
            guard let dc = self.dataChannels[peerKey] else {
                var queue = self.outgoingQueues[peerKey] ?? []
                queue.append(bytes)
                self.outgoingQueues[peerKey] = queue
                return
            }
            
            if dc.readyState != .open {
                var queue = self.outgoingQueues[peerKey] ?? []
                queue.append(bytes)
                self.outgoingQueues[peerKey] = queue
                return
            }
            
            if Int64(dc.bufferedAmount) > self.BUFFER_LOW_WATERMARK {
                var queue = self.outgoingQueues[peerKey] ?? []
                queue.append(bytes)
                self.outgoingQueues[peerKey] = queue
                return
            }
            
            do {
                let buffer = RTCDataBuffer(data: bytes, isBinary: true)
                let ok = dc.sendData(buffer)
                if !ok {
                    var queue = self.outgoingQueues[peerKey] ?? []
                    queue.append(bytes)
                    self.outgoingQueues[peerKey] = queue
                } else {
                    print(" [\(peerKey)] Sent \(bytes.count) bytes")
                }
            }
        }
    }
    
    // Flush one message for a peer if possible
    private func flushQueueIfNeeded(peerKey: String) {
        syncQueue.async(flags: .barrier) {
            guard let dc = self.dataChannels[peerKey] else { return }
            var queue = self.outgoingQueues[peerKey] ?? []
            if queue.isEmpty { return }
            if dc.readyState == .open && Int64(dc.bufferedAmount) <= self.BUFFER_LOW_WATERMARK {
                let frame = queue.removeFirst()
                let buffer = RTCDataBuffer(data: frame, isBinary: true)
                let ok = dc.sendData(buffer)
                if ok {
                    self.outgoingQueues[peerKey] = queue
                } else {
                    queue.insert(frame, at: 0)
                    self.outgoingQueues[peerKey] = queue
                    
                }
            } else {
                print("⏸ Queue not flushed for \(peerKey): state=\(dc.readyState), buffered=\(dc.bufferedAmount)")
            }
        }
    }
    
    // MARK: - Close / cleanup
    public func closePeer(targetUserId: String, targetDeviceId: String) {
        let key = "\(targetUserId)_\(targetDeviceId)"
        syncQueue.async(flags: .barrier) {
            if let dc = self.dataChannels.removeValue(forKey: key) { dc.close() }
            if let pc = self.peerConnections.removeValue(forKey: key) { pc.close() }
            self.pendingCandidates.removeValue(forKey: key)
            self.sessionIds.removeValue(forKey: key)
        }
    }
    
    public func closeAll() {
        syncQueue.async(flags: .barrier) {
            self.dataChannels.values.forEach { $0.close() }
            self.peerConnections.values.forEach { $0.close() }
            self.dataChannels.removeAll()
            self.peerConnections.removeAll()
            self.pendingCandidates.removeAll()
            self.outgoingQueues.removeAll()
            self.sessionIds.removeAll()
            self.envIdToPeer.removeAll()
            // Also clear dedupe caches for safety
            self.seenContentIdsByGroup.removeAll()
            self.recentEnvIdsBySender.removeAll()
        }
    }
    
    // MARK: - Utilities
    public func isChannelOpen(targetUserId: String, targetDeviceId: String) -> Bool {
        let key = "\(targetUserId)_\(targetDeviceId)"
        return syncQueue.sync { dataChannels[key]?.readyState == .open }
    }
    
    public func getPeerConnection(key: String) -> RTCPeerConnection? {
        return syncQueue.sync { peerConnections[key] }
    }
    
    // MARK: - Dedupe helpers (LRU sets)
    private func getOrCreateContentLRU(for groupId: String) -> LRUSet<String> {
        if let lru = seenContentIdsByGroup[groupId] { return lru }
        let lru = LRUSet<String>(capacity: seenContentCapacity)
        seenContentIdsByGroup[groupId] = lru
        return lru
    }
    
    private func getOrCreateEnvLRU(for senderDeviceId: String) -> LRUSet<Int64> {
        if let lru = recentEnvIdsBySender[senderDeviceId] { return lru }
        let lru = LRUSet<Int64>(capacity: recentEnvCapacity)
        recentEnvIdsBySender[senderDeviceId] = lru
        return lru
    }
}

extension GroupWebRtcManager {
    
    func getOfflinePeers(
        allMembers: [GroupMember],
        myUserId: String
    ) -> [GroupMember] {
        
        var offlineList: [GroupMember] = []
        
        let currentKeys = Array(peerConnections.keys)
        
        for member in allMembers {
            let memberId = String(member.userID ?? 0)
            
            // Exclude myself
            guard memberId != myUserId else { continue }
            
            let keyPrefix = "\(member.userID ?? 0)_"
            
            let isConnected = currentKeys.contains { $0.hasPrefix(keyPrefix) }
            
            if !isConnected {
                offlineList.append(member)
            }
        }
        
        return offlineList
    }
    
    func newGetOfflinePeers(
        allMembers: [GroupMember],
        myUserId: String
    ) -> [GroupMember] {
        
        var offlineList: [GroupMember] = []
        
        let _ = Array(peerConnections.keys)
        
        for member in allMembers {
            let memberId = String(member.userID ?? 0)
            
            // Exclude myself
            guard memberId != myUserId else { continue }
            
        //    let keyPrefix = "\(member.userID ?? 0)_"
            
          //  let isConnected = currentKeys.contains { $0.hasPrefix(keyPrefix) }
            
            //print("OfflineCheck Checking member=\(member.username ?? "") (userId=\(member.userID ?? 0)) " +
                //  "→ keyPrefix=\(keyPrefix) | connected=\(isConnected)")
            
           // if !isConnected {
                offlineList.append(member)
            //}
        }
        
        return offlineList
    }
    
    func deriveRecipientPkBase64(userId: String, groupId: String) -> String {
        let input = "\(userId)@\(groupId)"
        guard let inputData = input.data(using: .utf8) else { return "" }
        
        // Compute SHA-256 hash
        let hash = SHA256.hash(data: inputData)
        
        // Convert to Data
        let hashData = Data(hash)
        
        // Return Base64 (no line breaks)
        return hashData.base64EncodedString()
    }
    
}



// MARK: - Simple bounded LRU Set
private final class LRUSet<Element: Hashable> {
    private let capacity: Int
    private var set = Set<Element>()
    private var order = [Element]()
    private let lock = NSLock()
    
    init(capacity: Int) {
        self.capacity = max(1, capacity)
    }
    
    func contains(_ element: Element) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return set.contains(element)
    }
    
    func insert(_ element: Element) {
        lock.lock(); defer { lock.unlock() }
        if set.contains(element) {
            // Move to most-recent by removing old position in order
            if let idx = order.firstIndex(of: element) {
                order.remove(at: idx)
            }
            order.append(element)
            return
        }
        // New element
        set.insert(element)
        order.append(element)
        // Evict if over capacity
        if order.count > capacity, let evict = order.first {
            order.removeFirst()
            set.remove(evict)
        }
    }
}
