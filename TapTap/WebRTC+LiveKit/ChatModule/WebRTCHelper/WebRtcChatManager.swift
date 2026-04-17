//
//  WebRtcChatManager.swift
//  TapTap
//  Created by cqlm2 on 24/09/25.

import UIKit
import WebRTC
import Foundation
import CryptoKit
import Clibsodium
import Sodium

final class WebRtcChatManager: NSObject {
    
    static let shared = WebRtcChatManager()
    
    // MARK: - Constants
    private let TAG = "WebRtcChatManager"
    private let MAX_CHUNK_SIZE = 16 * 1024
    private let BUFFER_HIGH_WATERMARK: UInt64 = 256 * 1024
    private let BUFFER_LOW_WATERMARK: UInt64 = 64 * 1024
    private let chunkSyncQueue = DispatchQueue(label: "com.taptap.webrtc.chunkSyncQueue")

    // MARK: - WebRTC Objects
    private var factory: RTCPeerConnectionFactory?
    private var peerConnection: RTCPeerConnection?
    private var dataChannel: RTCDataChannel?
    
    // MARK: - Queues & State Management
    private var outgoingQueue: [Data] = []
    private var isSendingPaused = false
    
    // Message tracking for ACKs and retries
    
    private var messageSessions: [String: String] = [:] // [senderDeviceId: sessionId]
    private var lastReceivedMessageIds: [String: UInt64] = [:] // [senderDeviceId: lastMessageId]
    private var currentSessionId = UUID().uuidString
    
    private var pendingMessages: [String: (message: Data, retryCount: Int, timestamp: Date)] = [:]
    private var lastSentMessageId: UInt64 = 0
    
    // Incoming chunk handling
    private var incomingChunks: [String: [Data?]] = [:]
    private var incomingChunksCount: [String: Int] = [:]
    private var incomingChunksMeta: [String: ChunkMeta] = [:]
    
    // Encryption
    private let sodium = Sodium()
    private var encryptionKey: SymmetricKey?
    private var messageCounter: UInt64 = 0
    
    private var sodiumKey: Bytes?
    
    // Callbacks
    var onJsonMessage: (([String: Any]) -> Void)?
    var onFileReceived: ((String, String, String, Data, Int, String?, String, String) -> Void)?
    var onIceCandidate: ((RTCIceCandidate) -> Void)?
    var onConnectionState: ((RTCPeerConnectionState) -> Void)?
    var onMessageDelivered: ((String) -> Void)? // ACK callback
    
    // Pending answer callback if called before remote SDP
    private var pendingAnswerCallback: ((RTCSessionDescription) -> Void)?
    
    // Buffer remote ICE candidates
    private var pendingRemoteCandidates: [RTCIceCandidate] = []
    private var remoteDescriptionSet: Bool = false

    
    private override init() {
        super.init()
    }
    
    // MARK: - Encryption Setup
    func deriveKey(from roomId: String) {
        let digest = SHA256.hash(data: Data(roomId.utf8))
        sodiumKey = Array(digest)
    }
    
    
    // MARK: - Chunk Metadata
    private struct ChunkMeta {
        let messageType: Int
        let extensionStr: String?
        let totalChunks: Int
        let fromUserId: String
        let toUserId: String
        let messageId: String
        let replyToId: String
    }
    
    // MARK: - Message Envelope
    private struct MessageEnvelope: Codable {
        let conversationId: String
        let senderDeviceId: String
        let messageId: UInt64
        let sessionId: String
        let timestamp: TimeInterval
        let payload: Data
        let isAck: Bool
        let ackForMessageId: UInt64?
    }
    
    // MARK: - Factory
    func initFactory(roomID: String) {
        self.deriveKey(from: roomID)
        if factory != nil { return }
        factory = RTCPeerConnectionFactory()
    }
    
    // MARK: - PeerConnection Setup
    func createPeerConnection(
        isInitiator: Bool,
        iceServers: [RTCIceServer],
        onJsonMessage: @escaping ([String: Any]) -> Void,
        onFileReceived: @escaping (String, String, String, Data, Int, String?, String, String) -> Void,
        onIceCandidate: @escaping (RTCIceCandidate) -> Void,
        onConnectionState: ((RTCPeerConnectionState) -> Void)? = nil,
        onMessageDelivered: ((String) -> Void)? = nil) {
        guard let factory = factory else {
            fatalError("Call initFactory() first")
        }
      //  print("createPeerConnection iceServers---", iceServers)
        // Generate new session ID for this connection
        currentSessionId = UUID().uuidString
        
        self.onJsonMessage = onJsonMessage
        self.onFileReceived = onFileReceived
        self.onIceCandidate = onIceCandidate
        self.onConnectionState = onConnectionState
        self.onMessageDelivered = onMessageDelivered
        
        pendingRemoteCandidates.removeAll()
        remoteDescriptionSet = false
        
        let config = RTCConfiguration()
        config.iceServers = iceServers
        config.sdpSemantics = .unifiedPlan
        config.continualGatheringPolicy = .gatherContinually
            
        let constraints = RTCMediaConstraints(mandatoryConstraints: ["OfferToReceiveAudio": "false","OfferToReceiveVideo": "false"], optionalConstraints: nil)
        
        peerConnection = factory.peerConnection(with: config, constraints: constraints, delegate: self)
        if isInitiator {
            let dataChannelConfig = RTCDataChannelConfiguration()
            dataChannelConfig.isOrdered = true
            dataChannelConfig.isNegotiated = false
            dataChannelConfig.maxRetransmits = 3
            dataChannel = peerConnection?.dataChannel(forLabel: "chat", configuration: dataChannelConfig)
            dataChannel?.delegate = self
        }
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
    
    // MARK: - Message Sending with Encryption
    func sendMessage(_ model: ChatMessageModel) {
        let json: [String: Any] = [
            "id": model.id,
            "roomId": model.roomId,
            "senderId": model.senderId,
            "receiverId": model.receiverId,
            "messageType": model.messageType,
            "message": model.message,
            "timestamp": model.timestamp,
            "deliveryStatus": model.deliveryStatus,
            "isFromCurrentUser": model.isFromCurrentUser,
            "replyToId": model.replyToId
        ]
        sendJson(json: json)
    }
    
    func sendFile(msgID: String, roomId: String, senderId: String, receiverId: String, messageType: Int, fileData: Data, extensionStr: String?, isForward: Int = 0, timestamp:Int64, replyToId: String) {
        let chunks = Int(ceil(Double(fileData.count) / Double(MAX_CHUNK_SIZE)))
        let fileId = UUID().uuidString
        var offset = 0
        
        for index in 0..<chunks {
            let end = min(offset + MAX_CHUNK_SIZE, fileData.count)
            let part = fileData.subdata(in: offset..<end)
            let partBase64 = part.base64EncodedString()
            
            let json: [String: Any] = [
                "id": msgID,
                "roomId": roomId,
                "senderId": senderId,
                "receiverId": receiverId,
                "messageType": messageType,
                "message": partBase64, // base64 string (JSON safe)
                "extension": extensionStr ?? "",
                "isForword": isForward,
                "isChunk": 1,
                "fileId": fileId,
                "chunkIndex": index,
                "totalChunks": chunks,
                "timestamp": timestamp,
                "replyToId": replyToId
            ]
            sendJson(json: json)
            offset = end
        }
    }
    
    
    private func sendJson(json: [String: Any]) {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: json, options: [])
            let encryptedData = try encryptMessage(jsonData)
            let messageId = generateMessageId()
            
            let userId = json["senderId"] as? String ?? "0"
            let user2Id = json["receiverId"] as? String ?? "0"
            let conversationId = "conv_\(min(userId, user2Id))_\(max(userId, user2Id))"
            
            let envelope = MessageEnvelope(
                conversationId: conversationId,
                senderDeviceId: UIDevice.current.identifierForVendor?.uuidString ?? "unknown",
                messageId: messageId,
                sessionId: currentSessionId, // ADD THIS
                timestamp: Date().timeIntervalSince1970,
                payload: encryptedData,
                isAck: false,
                ackForMessageId: nil
            )
            
            let envelopeData = try JSONEncoder().encode(envelope)
            sendData(envelopeData, messageId: "\(messageId)")
        } catch {
            print("\(TAG): Encryption/Serialization error: \(error)")
        }
    }
    
    private func sendAck(forMessageId messageId: UInt64) {
        do {
            let envelope = MessageEnvelope(
                conversationId: "ack",
                senderDeviceId: UIDevice.current.identifierForVendor?.uuidString ?? "unknown",
                messageId: generateMessageId(),
                sessionId: self.currentSessionId, // CORRECT
                timestamp: Date().timeIntervalSince1970,
                payload: Data(), // Empty payload for ACK
                isAck: true,
                ackForMessageId: messageId
            )
            
            let envelopeData = try JSONEncoder().encode(envelope)
            sendData(envelopeData, messageId: "ack_\(messageId)")
            
        } catch {
            print("\(TAG): ACK send error: \(error)")
        }
    }
    
    private func sendData(_ data: Data, messageId: String) {
        guard let dc = dataChannel else {
            // Store in encrypted outbox for retry
            storeInOutbox(data, messageId: messageId)
            return
        }
        
        if dc.readyState != .open || isSendingPaused {
            storeInOutbox(data, messageId: messageId)
            return
        }
        
        let buffer = RTCDataBuffer(data: data, isBinary: true)
        let ok = dc.sendData(buffer)
        if ok {
            
            // Store in pending messages for ACK tracking
            pendingMessages[messageId] = (data, 0, Date())
            
            // Set up retry timer
            setupRetryTimer(for: messageId)
        } else {
            storeInOutbox(data, messageId: messageId)
        }
    }
    
    // MARK: - Outbox Management
    private func storeInOutbox(_ data: Data, messageId: String) {
        outgoingQueue.append(data)
        pendingMessages[messageId] = (data, 0, Date())
        
        // Encrypt and save to persistent storage
       // saveToPersistentOutbox(data, messageId: messageId)
    }
    
    private func saveToPersistentOutbox(_ data: Data, messageId: String) {
        // Encrypt data for storage
        do {
            let encryptedData = try encryptMessage(data)
            
            // Store in Keychain or encrypted file
            let keychainItem = [
                kSecClass: kSecClassGenericPassword,
                kSecAttrAccount: messageId,
                kSecValueData: encryptedData,
                kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            ] as CFDictionary
            
            SecItemAdd(keychainItem, nil)
            
        } catch {
            print("\(TAG): Failed to save to outbox: \(error)")
        }
    }
    
    private func removeFromOutbox(messageId: String) {
        pendingMessages.removeValue(forKey: messageId)
        
        // Remove from Keychain
//        let query = [
//            kSecClass: kSecClassGenericPassword,
//            kSecAttrAccount: messageId
//        ] as CFDictionary
//        
//        SecItemDelete(query)
    }
    
    // MARK: - Retry Logic
    private func setupRetryTimer(for messageId: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
            guard let self = self,
                  let pending = self.pendingMessages[messageId],
                  pending.retryCount < 3 else { return }
            
            if self.isDataChannelOpen() {
                self.retrySendMessage(messageId: messageId, data: pending.message, retryCount: pending.retryCount + 1)
            }
        }
    }
    
    private func retrySendMessage(messageId: String, data: Data, retryCount: Int) {
        let buffer = RTCDataBuffer(data: data, isBinary: true)
        let ok = dataChannel?.sendData(buffer) ?? false
        
        if ok {
            pendingMessages[messageId] = (data, retryCount, Date())
            setupRetryTimer(for: messageId)
        }
    }
    
    // MARK: - Queue Management with Backpressure
    private func flushQueueIfNeeded() {
        guard let dc = dataChannel, dc.readyState == .open, !isSendingPaused else { return }
        
        while !outgoingQueue.isEmpty && dc.bufferedAmount <= BUFFER_HIGH_WATERMARK {
            let data = outgoingQueue.removeFirst()
            let buffer = RTCDataBuffer(data: data, isBinary: true)
            let ok = dc.sendData(buffer)
            
            if !ok {
                outgoingQueue.insert(data, at: 0)
                break
            }
        }
        
        // Update backpressure state
        isSendingPaused = dc.bufferedAmount > BUFFER_HIGH_WATERMARK
    }
    
    // MARK: - Message ID Generation
    private func generateMessageId() -> UInt64 {
        lastSentMessageId += 1
        return lastSentMessageId
    }
    
    // MARK: - Offer / Answer
    func createOffer(completion: @escaping (RTCSessionDescription) -> Void) {
        let constraints = RTCMediaConstraints(
            mandatoryConstraints: [
                "OfferToReceiveAudio": "false",
                "OfferToReceiveVideo": "false"
            ],
            optionalConstraints: nil
        )
        
        peerConnection?.offer(for: constraints) { [weak self] sdp, error in
            if let sdp = sdp {
                self?.peerConnection?.setLocalDescription(sdp, completionHandler: { err in
                    if let err = err {
                        print("\(self?.TAG ?? "") setLocalDescription error: \(err.localizedDescription)")
                    }
                    completion(sdp)
                })
            } else if let error = error {
                print("\(self?.TAG ?? "") createOffer error: \(error.localizedDescription)")
            }
        }
    }
    
    func createAnswer(completion: @escaping (RTCSessionDescription) -> Void) {
        guard let pc = peerConnection else { return }
        let state = pc.signalingState
        if state == .haveRemoteOffer || state == .haveLocalPrAnswer {
            createAnswerInternal(completion: completion)
        } else {
            pendingAnswerCallback = completion
        }
    }
    
    private func createAnswerInternal(completion: @escaping (RTCSessionDescription) -> Void) {
        let constraints = RTCMediaConstraints(
            mandatoryConstraints: [
                "OfferToReceiveAudio": "false",
                "OfferToReceiveVideo": "false"
            ],
            optionalConstraints: nil
        )
        
        peerConnection?.answer(for: constraints) { [weak self] sdp, error in
            if let sdp = sdp {
                self?.peerConnection?.setLocalDescription(sdp, completionHandler: { _ in
                    completion(sdp)
                })
            } else if let error = error {
                print("\(self?.TAG ?? "") createAnswer error: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Remote SDP & ICE
    func setRemoteDescription(_ desc: RTCSessionDescription) {
        peerConnection?.setRemoteDescription(desc, completionHandler: { [weak self] error in
            if error == nil {
                self?.remoteDescriptionSet = true
                self?.pendingRemoteCandidates.forEach { self?.peerConnection?.add($0) }
                self?.pendingRemoteCandidates.removeAll()
                if let pending = self?.pendingAnswerCallback {
                    self?.pendingAnswerCallback = nil
                    self?.createAnswerInternal(completion: pending)
                }
            } else {
                print("\(self?.TAG ?? "") setRemoteDescription error: \(error!.localizedDescription)")
            }
        })
    }
    
    func addIceCandidate(_ candidate: RTCIceCandidate) {
        guard let pc = peerConnection else {
            pendingRemoteCandidates.append(candidate)
            return
        }
        
        if !remoteDescriptionSet {
            pendingRemoteCandidates.append(candidate)
            return
        }
        
        pc.add(candidate)
    }
    
    // MARK: - Close / Restart
    func closeConnection() {
        dataChannel?.close()
        peerConnection?.close()
        dataChannel = nil
        peerConnection = nil
        outgoingQueue.removeAll()
        incomingChunks.removeAll()
        incomingChunksCount.removeAll()
        incomingChunksMeta.removeAll()
        pendingRemoteCandidates.removeAll()
        remoteDescriptionSet = false
        pendingAnswerCallback = nil
        isSendingPaused = false
        pendingMessages.removeAll()
    }
    
    func isDataChannelOpen() -> Bool {
        return dataChannel?.readyState == .open
    }
    
    func hasActivePeerConnection() -> Bool {
        return peerConnection != nil
    }
    
    func canDeliverDirectly() -> Bool {
      guard let pc = peerConnection else { return false }
      return pc.connectionState == .connected && dataChannel?.readyState == .open
    }

    
}

// MARK: - RTCDataChannelDelegate
extension WebRtcChatManager: RTCDataChannelDelegate {
    func dataChannelDidChangeState(_ dataChannel: RTCDataChannel) {
        
        switch dataChannel.readyState {
        case .open:
            flushQueueIfNeeded()
        case .closed, .closing:
            isSendingPaused = true
        default:
            break
        }
    }
    
    func dataChannel(_ dataChannel: RTCDataChannel, didReceiveMessageWith buffer: RTCDataBuffer) {
        
        guard buffer.isBinary else {
            print("\(TAG): Received non-binary message, ignoring")
            return
        }
        
        handleIncomingData(buffer.data)
    }

    
    private func handleIncomingData(_ data: Data) {
        do {
            let envelope = try JSONDecoder().decode(MessageEnvelope.self, from: data)

            if envelope.isAck {
                if let ackForId = envelope.ackForMessageId {
                    handleReceivedAck(for: "\(ackForId)")
                }
                return
            }

            let senderId = envelope.senderDeviceId
            let incomingSessionId = envelope.sessionId
            
            // Check if sender has new session
            if let existingSessionId = messageSessions[senderId], existingSessionId != incomingSessionId {
                // New session detected - reset tracking for this sender
                lastReceivedMessageIds.removeValue(forKey: senderId)
            }
            
            // Update session tracking
            messageSessions[senderId] = incomingSessionId
            
            // Check for duplicates
            if let lastSeenId = lastReceivedMessageIds[senderId], envelope.messageId <= lastSeenId {
                print("\(TAG): Duplicate message ignored from \(senderId) (msgId: \(envelope.messageId))")
                sendAck(forMessageId: envelope.messageId)
                return
            }

            // Process new message
            lastReceivedMessageIds[senderId] = envelope.messageId
            sendAck(forMessageId: envelope.messageId)
            let decryptedData = try decryptMessage(envelope.payload)
            handleDecryptedPayload(decryptedData)

        } catch {
            print("\(TAG): Failed to process incoming message: \(error)")
        }
    }
    
    
    
    private func handleReceivedAck(for messageId: String) {
       removeFromOutbox(messageId: messageId)
        onMessageDelivered?(messageId)
    }
    
    private func handleDecryptedPayload(_ data: Data) {
        if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            if let isChunk = json["isChunk"] as? Int, isChunk == 1 {
                handleIncomingChunk(json: json)
            } else {
                onJsonMessage?(json)
            }
        }
    }
    
    func dataChannel(_ dataChannel: RTCDataChannel, didChangeBufferedAmount amount: UInt64) {
        // Handle backpressure
        if amount <= BUFFER_LOW_WATERMARK && isSendingPaused {
            isSendingPaused = false
            flushQueueIfNeeded()
        } else if amount > BUFFER_HIGH_WATERMARK {
            isSendingPaused = true
        }
    }
    
}

// MARK: - PeerConnectionDelegate
extension WebRtcChatManager: RTCPeerConnectionDelegate {
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceGatheringState) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange stateChanged: RTCSignalingState) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didAdd stream: RTCMediaStream) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove stream: RTCMediaStream) {}
    
    func peerConnectionShouldNegotiate(_ peerConnection: RTCPeerConnection) {}
    
    // Add better ICE connection state monitoring
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceConnectionState) {
        switch newState {
        case .connected:
            print("✅ ICE Connected")
        case .failed:
            print("❌ ICE Failed - restarting connection")
        case .disconnected:
            print("🔌 ICE Disconnected")
        default:
            break
        }
    }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCPeerConnectionState) {
        DispatchQueue.main.async {
            switch newState {
            case .connecting:
                print("🔄 WebRTC connecting")
            case .connected:
                print("✅ WebRTC connected")
                self.flushQueueIfNeeded()
            case .disconnected:
                print("⚠️ Disconnected, trying to reconnect…")
            case .failed:
                print("❌ Connection failed, closing")
                self.closeConnection()
            case .closed:
                print("🔒 Connection closed")
            default:
                print("ℹ️ PeerConnection state: \(newState)")
            }
            
            self.onConnectionState?(newState)
        }
    }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didGenerate candidate: RTCIceCandidate) {
        onIceCandidate?(candidate)
    }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove candidates: [RTCIceCandidate]) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didOpen dataChannel: RTCDataChannel) {
        self.dataChannel = dataChannel
        self.dataChannel?.delegate = self
    }
}

// MARK: - Chunk Handling
private extension WebRtcChatManager {
    
    private func handleIncomingChunk(json: [String: Any]) {
        chunkSyncQueue.sync {
            guard
                let fileId = json["fileId"] as? String,
                let chunkIndex = json["chunkIndex"] as? Int,
                let totalChunks = json["totalChunks"] as? Int,
                let messageBase64 = json["message"] as? String,
                let messageData = Data(base64Encoded: messageBase64),
                let messageType = json["messageType"] as? Int,
                let messageId = json["id"] as? String
            else { return }
            let replyToId = json["replyToId"] as? String ?? ""
            // Deduplication
            if let existingChunks = incomingChunks[fileId],
               chunkIndex < existingChunks.count,
               existingChunks[chunkIndex] != nil {
                print("\(TAG): Duplicate chunk ignored \(fileId)_\(chunkIndex)")
                return
            }
            
            let extensionStr = json["extension"] as? String
            let fromUserId = json["senderId"] as? String ?? "-1"
            let toUserId = json["receiverId"] as? String ?? "-1"
            
            if incomingChunks[fileId] == nil {
                incomingChunks[fileId] = Array(repeating: nil, count: totalChunks)
                incomingChunksCount[fileId] = 0
                incomingChunksMeta[fileId] = ChunkMeta(
                    messageType: messageType,
                    extensionStr: extensionStr,
                    totalChunks: totalChunks,
                    fromUserId: fromUserId,
                    toUserId: toUserId,
                    messageId: messageId,
                    replyToId: replyToId
                )
            }
            
            if incomingChunks[fileId]![chunkIndex] == nil {
                incomingChunks[fileId]![chunkIndex] = messageData
                incomingChunksCount[fileId]! += 1
            }
            
            if incomingChunksCount[fileId]! == totalChunks {
                let fileData = incomingChunks[fileId]!.compactMap { $0 }.reduce(Data(), +)
                if let meta = incomingChunksMeta[fileId] {
                    onFileReceived?(fileId, meta.messageId, meta.replyToId, fileData, meta.messageType, meta.extensionStr, meta.fromUserId, meta.toUserId)
                }
                incomingChunks.removeValue(forKey: fileId)
                incomingChunksCount.removeValue(forKey: fileId)
                incomingChunksMeta.removeValue(forKey: fileId)
            }
        }
    }
    
}

// MARK: - Send Control
extension WebRtcChatManager {
    
    @discardableResult
       func sendControl(roomId: String, controlJson: [String: Any]) -> UInt64 {
           let messageId = generateMessageId()
           
           DispatchQueue.global(qos: .background).async {
               do {
                   // Encrypt control JSON
                   
                   let jsonData = try JSONSerialization.data(withJSONObject: controlJson, options: [])
                   let encryptedData = try self.encryptMessage(jsonData)
                  
                   
                   // Build envelope
                   let envelope = MessageEnvelope(
                       conversationId: roomId,
                       senderDeviceId: UIDevice.current.identifierForVendor?.uuidString ?? "unknown",
                       messageId: messageId,
                       sessionId: self.currentSessionId,
                       timestamp: Date().timeIntervalSince1970,
                       payload: encryptedData,
                       isAck: false,
                       ackForMessageId: nil
                   )
                   
                   // Send immediately if DataChannel open
                   if self.isDataChannelOpen() {
                       
                       let envelopeData = try JSONEncoder().encode(envelope)
                       self.sendData(envelopeData, messageId: "\(messageId)")
                       
                       if let cmd = controlJson["command"] as? String {
                           //print("Sent control envelope: \(cmd)")
                       }
                   }
                   
               } catch {
                   print("sendControl failed: \(error)")
               }
           }
           
           return messageId
       }
    
    func deriveRecipientPkBase64(userId: String, roomId: String) -> String {
       let input = "\(userId)@\(roomId)"
       guard let inputData = input.data(using: .utf8) else { return "" }
       
       // Compute SHA-256 hash
       let hash = SHA256.hash(data: inputData)
       
       // Convert to Data
       let hashData = Data(hash)
       
       // Return Base64 (no line breaks)
       return hashData.base64EncodedString()
   }
    
    
}

// MARK: - Utility Extensions
extension Data {
    init(randomBytes count: Int) {
        var bytes = [UInt8](repeating: 0, count: count)
        _ = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        self.init(bytes)
    }
}


