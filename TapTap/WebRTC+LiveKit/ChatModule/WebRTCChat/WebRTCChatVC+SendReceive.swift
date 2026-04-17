//
//  WebRTCChatVC+SendReceive.swift
//  TapTap
//
//  Created by cqlm2 on 10/10/25.
//

import Foundation
import UIKit

extension WebRTCChatVC {
    
    
    func saveMessage(msgId: String, text: String, timestamp: Int64, isSentByMe: Bool,replyToId: String) {
        guard let user = self.userEntity else { return }
            
        // Save in background context
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgId,toUserID: user.id ?? "", senderId: String(Store.userDetails?.id ?? 0), receiverId: user.id ?? "", userName: self.userName, userImage: self.userImage, roomID: self.roomId, text: text, isSentByMe: isSentByMe, msgType: ChatMessageType.plainText.rawValue, timestamp: timestamp,replyToId: replyToId) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                
                DispatchQueue.main.async {
                    self.messageEntity.append(newMessage)
                }
            }
        }
    
    func sendMailBox(innerJson: [String: Any], sendPush: Bool) {
        do {
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message
            let encryptedData = try WebRtcChatManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            let recipientPkString = WebRtcChatManager.shared.deriveRecipientPkBase64(userId: (self.otherUserID), roomId: self.roomId)
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString, topic: "single_chat", ciphertextBlob: base64Cipher, messageType: 1, sendPush: sendPush)
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
        
    }
    
    func sendMailBoxMedia(msgID: String, roomId: String, senderId: String, receiverId: String, messageType: Int, fileData: Data, extensionStr: String, isForward: Int = 0, timestamp:Int64, replyToId: String, sendPush: Bool) {
        do {
            
            let innerJson : [String: Any] = ["id": msgID, "roomId": roomId, "senderId": senderId, "receiverId": receiverId, "messageType": messageType, "message": fileData.base64EncodedString(), "extension": extensionStr, "timestamp": timestamp, "replyToId": replyToId]
            
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message
            let encryptedData = try WebRtcChatManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            let recipientPkString = WebRtcChatManager.shared.deriveRecipientPkBase64(userId: (self.otherUserID), roomId: self.roomId)
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString, topic: "single_chat", ciphertextBlob: base64Cipher, messageType: messageType, sendPush: sendPush)
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
        
    }
    
    
    func msgDeleteForMe(with data: OneToOneChat) {
        guard let msgId = data.id else { return }
        
        if let index = self.messageEntity.firstIndex(where: {$0.id == msgId}) {
            self.messageEntity.remove(at: index)
        }
        
        CoreDataHelper.shared.deleteSingleMessage(withId: msgId, roomId: self.roomId)
    }
    
    func msgDeleteForBoth(with data: OneToOneChat) {
        
        guard let targetId = data.id else { return }
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        let controlJson: [String: Any] = ["command": "delete_message", "targetId": targetId, "roomId": self.roomId, "senderId": String(Store.userDetails?.id ?? 0), "receiverId": String(self.otherUserID), "timestamp": timeStammp ]
        
        if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
            self.messageEntity.remove(at: index)
        }
        
        CoreDataHelper.shared.deleteSingleMessage(withId: targetId, roomId: self.roomId)
        
        if WebRtcChatManager.shared.canDeliverDirectly() {
            WebRtcChatManager.shared.sendControl(roomId: self.roomId, controlJson: controlJson)
        } else {
            self.sendMailBox(innerJson: controlJson, sendPush: false)
        }
    }
    
    
    func editTextMessage(with data: OneToOneChat,newText: String) {
        
        guard let targetId = data.id else { return }
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        self.isMsgEdit = false
        self.msgEditObj = nil
        self.replyVw.isHidden = true
        self.msgTextView.text = ""
        
        let controlJson: [String: Any] = ["command": "edit_message", "targetId": targetId, "newText": newText, "roomId": self.roomId, "senderId": String(Store.userDetails?.id ?? 0), "receiverId": String(self.otherUserID), "timestamp": timeStammp ]
        
        CoreDataHelper.shared.editTextMessage(msgId: targetId, newText: newText) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                        self.messageEntity[index].message = newText
                        let indexPath = IndexPath(row: index, section: 0)
                        self.chatTableView.reloadRows(at: [indexPath], with: .none)
                    }
                }
            }
        }
        
        if WebRtcChatManager.shared.canDeliverDirectly() {
            WebRtcChatManager.shared.sendControl(roomId: self.roomId, controlJson: controlJson)
        } else {
            self.sendMailBox(innerJson: controlJson, sendPush: false)
            
        }
    }
    
    
    func reactionOnMessage(with data: OneToOneChat,reaction: String) {
        
        guard let targetId = data.id else { return }
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        
        let controlJson: [String: Any] = ["command": "reaction_update", "targetId": targetId, "emoji": reaction, "roomId": self.roomId, "userId": String(Store.userDetails?.id ?? 0), "timestamp": timeStammp ]
        
        let reactionJson = putReaction(json: data.reactions ?? "", userId: String(Store.userDetails?.id ?? 0), emoji: reaction)
        
        CoreDataHelper.shared.reactionOnMessage(msgId: targetId, reaction: reactionJson) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                        self.messageEntity[index].reactions = reactionJson
                        let indexPath = IndexPath(row: index, section: 0)
                        self.chatTableView.reloadRows(at: [indexPath], with: .none)
                    }
                }
            }
        }
        
        if WebRtcChatManager.shared.canDeliverDirectly() {
            WebRtcChatManager.shared.sendControl(roomId: self.roomId, controlJson: controlJson)
        } else {
//            if data.senderId == self.otherUserID {
//                self.walletViewModel.sendPushToReceiver(userId: self.otherUserID, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
//            }
                
            self.sendMailBox(innerJson: controlJson, sendPush: true)
        }
    }
  
    func handleIncomingCommand(with json: [String: Any]) {
        if let command = json["command"] as? String {
            
            switch command {
                
            //case "read_message":
            //    self.handleRemoteReadMsg(with: json)
            case "file_update":
                guard let roomId = json["roomId"] as? String, roomId == self.roomId else { return }
                self.showArrivalMessage()
                self.getMailBoxList(showLoader: false)
            case "reaction_update":
                self.handleRemoteReaction(with: json)
            case "delete_message":
                self.handleRemoteDeleteMsg(json: json)
            case "edit_message":
                self.handleRemoteEditMsg(with: json)
            default:
                break
            }
        }
    }
    
    func handleRemoteReadMsg(with json: [String: Any]) {
        
        let readerId = json["readerId"] as? String ?? ""
        
        // Ignore my own READ echo
        if readerId == "\(Store.userDetails?.id ?? 0)" {
            print("SEEN_DEBUG: Ignoring self READ echo")
            return
        }
        
        let readUptoTs = json["readUptoTs"] as? Int64 ?? -1
        print("readUptoTs", readUptoTs)
        if readUptoTs <= 0 { return }
        
        DispatchQueue.main.async {
            
            for (_, msg) in self.messageEntity.enumerated() {
                
                if msg.isFromCurrentUser,
                   msg.deliveryStatus != 2,
                   (msg.timestamp) <= readUptoTs {
                    
                    // Create updated copy
                   
                    msg.deliveryStatus = 2
                    guard let msgId = msg.id else { return }
                    
                    // Update source list
                    //self.messages[index] = updated
                    
                    // Update adapter properly (NOT reload/notifyItem)
                    if let index = self.messageEntity.firstIndex(where: {$0.id == msgId}) {
                        let indexPath = IndexPath(row: index, section: 0)
                        self.chatTableView.reloadRows(at: [indexPath], with: .none)
                    }
                    
                    // Persist in DB
                    DispatchQueue.global(qos: .background).async {
                        CoreDataHelper.shared.updateDeliveryStatus(msgId: msgId, deliveryStatus: 2)
                    }
                    
                    print("SEEN_DEBUG: Sender READ applied → msgId=\(msg.id ?? ""), status=\(msg.deliveryStatus)"
                    )
                }
            }
        }
    }
    
    
    func handleRemoteReaction(with json: [String: Any]) {
        if let fromUser = json["userId"] as? String, let emoji = json["emoji"] as? String,let targetId = json["targetId"] as? String  {
            if fromUser != String(Store.userDetails?.id ?? 0) {
                guard let dataObj = self.messageEntity.first(where: {$0.id == targetId}) else { return }
                let reactionJson = putReaction(json: dataObj.reactions ?? "", userId: fromUser, emoji: emoji)
                
                CoreDataHelper.shared.reactionOnMessage(msgId: targetId, reaction: reactionJson) { [weak self] success in
                    guard let self = self else { return }
                    if success {
                        DispatchQueue.main.async {
                            if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                                self.messageEntity[index].reactions = reactionJson
                                let indexPath = IndexPath(row: index, section: 0)
                                self.chatTableView.reloadRows(at: [indexPath], with: .none)
                            }
                        }
                    }
                }
            }
        }
    }
    
    func handleRemoteEditMsg(with json: [String: Any]) {
        if let newText = json["newText"] as? String, let targetId = json["targetId"] as? String  { // update text message message
            CoreDataHelper.shared.editTextMessage(msgId: targetId, newText: newText) { [weak self] success in
                guard let self = self else { return }
                if success {
                    DispatchQueue.main.async {
                        if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                            self.messageEntity[index].message = newText
                            let indexPath = IndexPath(row: index, section: 0)
                            self.chatTableView.reloadRows(at: [indexPath], with: .none)
                        }
                    }
                }
            }
        }
    }
    
    func handleRemoteDeleteMsg(json: [String: Any]) {
        guard let targetId = json["targetId"] as? String else { return }
        if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
            self.messageEntity.remove(at: index)
        }
        CoreDataHelper.shared.deleteSingleMessage(withId: targetId, roomId: self.roomId)
    }
    
    func handleIncomingJson(_ json: [String: Any]) {
        // Parse message
        
        guard let messageType = json["messageType"] as? Int,
              let msg = json["message"] as? String, let msgId = json["id"] as? String else { return }
        let timeStamp = (Int64(Date().timeIntervalSince1970))
        let replyId = (json["replyToId"] as? String) ?? ""
        // Save the message in background context
        guard let user = self.userEntity else { return }
        
        let lastMsg = messageType == 10 ? getCallLastMessage(msg) : nil
        
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgId, toUserID: user.id ?? "", senderId: user.id ?? "", receiverId: String(Store.userDetails?.id ?? 0), userName: self.userName, userImage: self.userImage, roomID: self.roomId, text: msg, isSentByMe: false, msgType: messageType, timestamp: timeStamp, replyToId: replyId, lastMessage: lastMsg) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            
            DispatchQueue.main.async {
                self.playSendMsgSound()
                self.messageEntity.append(newMessage)
                self.markMessagesAsRead()
            }
        }
    }

    func getCallLastMessage(_ jsonString: String?) -> String {
        
        guard let jsonString = jsonString,
              !jsonString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              jsonString.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("{"),
              let data = jsonString.data(using: .utf8) else {
            return "📞 Call"
        }
        
        do {
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                
                let callType = json["call_type"] as? String ?? "call"
                let status = json["status"] as? String ?? ""
                
                let icon = (callType == "video") ? "🎥" : "📞"
                
                if status == "missed" {
                    return "\(icon) Missed \(callType) call"
                } else {
                    return "\(icon) \(callType.capitalized) call"
                }
            } else {
                return "📞 Call"
            }
            
        } catch {
            return "📞 Call"
        }
    }
    
    
    func handleIncomingImage(data: Data, msgId: String, replyToId: String) {
        guard let user = self.userEntity else { return }
        
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgId, toUserID: user.id ?? "", senderId: String(self.otherUserID), receiverId: String(Store.userDetails?.id ?? 0), userName: self.userName, userImage: self.userImage, roomID: self.roomId, text: "\u{2B12} Photo", isSentByMe: false, msgType: ChatMessageType.image.rawValue, timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,chatImage: data,chatMediaType: (ChatMediaMsgType.image.rawValue)) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            
            DispatchQueue.main.async {
                self.playSendMsgSound()
                self.messageEntity.append(newMessage)
            }
        }
    }
    
    
    func handleIncomingMediaUrl(json: [String: Any], messageType: Int) {
        guard let user = self.userEntity else { return }
        
        let msgid = "\(json["id"] ?? "")"
      //  let extensionStr = "\(json["extension"] ?? "")"
        let message = "\(json["message"] ?? "")"
        let mediaUrl = "\(json["mediaUrl"] ?? "")"
        let chatMediaType = messageType - 1
        
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgid, toUserID: user.id ?? "", senderId: String(self.otherUserID), receiverId: String(Store.userDetails?.id ?? 0), userName: self.userName, userImage: self.userImage, roomID: self.roomId, text: message, isSentByMe: false, msgType: messageType, timestamp: Int64(Date().timeIntervalSince1970), replyToId: "", mediaPostUrl: mediaUrl, chatMediaType: Int16(chatMediaType)) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            
            DispatchQueue.main.async {
                self.playSendMsgSound()
                self.messageEntity.append(newMessage)
            }
        }
        
    }
    
    func handleIncomingVideo(videoData: Data, msgId: String, replyToId: String) {
        guard let userId = userEntity?.id,
              let receiverId = Store.userDetails?.id else { return }
        
        // Save video to Documents/Videos
        guard let fileName = VideoHelper.saveVideo(data: videoData) else { return }
        
        // Save message in Core Data (store filename)
        CoreDataHelper.shared.backgroundSaveMessage(
            msgId: msgId,
            toUserID: userId,
            senderId: String(otherUserID),
            receiverId: String(receiverId),
            userName: self.userName, userImage: self.userImage,
            roomID: roomId,
            text: "\u{25B6} Video",
            isSentByMe: false,
            msgType: ChatMessageType.video.rawValue,
            timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,
            chatVideo: fileName, // store only filename
            chatMediaType: ChatMediaMsgType.video.rawValue
        ) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            DispatchQueue.main.async {
                self.playSendMsgSound()
                self.messageEntity.append(newMessage)
            }
        }
    }
    
    func handleIncomingAudio(audioData: Data, msgId: String, replyToId: String) {
        guard let userId = userEntity?.id,
              let receiverId = Store.userDetails?.id else { return }

        let fileManager = FileManager.default

        do {
            // Create persistent folder
            let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let audiosFolder = docsURL.appendingPathComponent("Audios", isDirectory: true)
            if !fileManager.fileExists(atPath: audiosFolder.path) {
                try fileManager.createDirectory(at: audiosFolder, withIntermediateDirectories: true)
            }

            // Generate file name
            let fileName = UUID().uuidString + ".m4a"
            let savedAudioURL = audiosFolder.appendingPathComponent(fileName)

            // Write audio data
            try audioData.write(to: savedAudioURL, options: .atomic)

            // ✅ Store only filename
            CoreDataHelper.shared.backgroundSaveMessage(
                msgId: msgId,
                toUserID: userId,
                senderId: String(otherUserID),
                receiverId: String(receiverId),
                userName: self.userName, userImage: self.userImage,
                roomID: roomId,
                text: "\u{266A} Audio",
                isSentByMe: false,
                msgType: ChatMessageType.audio.rawValue,
                timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,
                chatAudio: fileName, // ✅ Only filename stored
                chatMediaType: ChatMediaMsgType.audio.rawValue
            ) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                DispatchQueue.main.async {
                    self.playSendMsgSound()
                    self.messageEntity.append(newMessage)
                }
            }

        } catch {
            print("Error saving incoming audio:", error.localizedDescription)
        }
    }

    
    func handleIncomingDoc(docData: Data, msgId: String, replyToId: String) {
        guard let userId = userEntity?.id,
              let receiverId = Store.userDetails?.id else { return }

        let fileManager = FileManager.default

        do {
            // Create persistent folder
            let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let pdfsFolder = docsURL.appendingPathComponent("PDFs", isDirectory: true)
            if !fileManager.fileExists(atPath: pdfsFolder.path) {
                try fileManager.createDirectory(at: pdfsFolder, withIntermediateDirectories: true)
            }

            // Create unique name
            let fileName = "Document_" + UUID().uuidString + ".pdf"
            let savedPDFURL = pdfsFolder.appendingPathComponent(fileName)
            try docData.write(to: savedPDFURL, options: .atomic)

            // ✅ Save *only fileName* in Core Data
            CoreDataHelper.shared.backgroundSaveMessage(
                msgId: msgId,
                toUserID: userId,
                senderId: String(otherUserID),
                receiverId: String(receiverId),
                userName: self.userName, userImage: self.userImage,
                roomID: roomId,
                text: fileName,
                isSentByMe: false,
                msgType: ChatMessageType.pdf.rawValue,
                timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,
                chatDocument: fileName, // store relative name
                chatMediaType: ChatMediaMsgType.pdf.rawValue
            ) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                DispatchQueue.main.async {
                    self.playSendMsgSound()
                    self.messageEntity.append(newMessage)
                }
            }
        } catch {
            print("Error saving incoming PDF:", error.localizedDescription)
        }
    }
}

extension WebRTCChatVC {
    
    func handleIncomingMailBox(mailboxItem: [MailboxItem]?) {
        guard let items = mailboxItem, !items.isEmpty else { return }
    
        // Shared actor to collect results
        let store = MailboxProcessingStore()

        Task {
            await withTaskGroup(of: Void.self) { group in
                for item in items {
                    group.addTask { [weak self] in
                        guard let self = self else { return }
                        await self.processSingleMailboxItem(item, store: store)
                    }
                }
            }

            // All tasks finished here

            // Retrieve thread-safe stored values
            let idsToDelete = await store.idsToDelete
            let textMessages = await store.textMessages
            let mediaMessages = await store.mediaMessages
            let postMediaMessages = await store.postMediaMessages

            // Save text messages on main thread
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                for msg in textMessages {
                    self.handleIncomingJson(msg)
                }
            }

            // Save media messages on background
            Task { [weak self] in
                guard let self = self else { return }
                await MainActor.run {
                    for media in mediaMessages {
                        self.handleReceivedFile(fileId: "", msgId: media.msgid, replyToId: media.replyToId, data: media.data, messageType: media.msgType, extensionStr: media.extensionStr)
                    }
                }
            }

            // Save post media url
            Task { [weak self] in
                guard let self = self else { return }
                await MainActor.run {
                    for media in postMediaMessages {
                        self.handleIncomingMediaUrl(json: media.json, messageType: media.msgType)
                    }
                }
            }
            
            
            // Delete mailbox items
            if !idsToDelete.isEmpty {
                let recipientPk = WebRtcChatManager.shared.deriveRecipientPkBase64(userId: String(Store.userDetails?.id ?? 0), roomId: self.roomId)

                DispatchQueue.main.async { [weak self] in
                    self?.mailBoxVM.deleteMailBoxAPI(ids: idsToDelete, recipientPk: recipientPk)
                }
            }
            
            
            Task { @MainActor in
                self.markMessagesAsRead()
            }
            
        }
    }

    
    
    private func processSingleMailboxItem(_ item: MailboxItem, store: MailboxProcessingStore) async {

        guard let cipher = item.ciphertextBlob,
              let encryptedData = Data(base64Encoded: cipher) else { return }

        do {
            let decrypted = try WebRtcChatManager.shared.decryptMessage(encryptedData)

            guard let json = try JSONSerialization.jsonObject(with: decrypted, options: []) as? [String: Any] else { return }

            // Add to delete queue
            await store.addDeleteId(item.id ?? "")

            // Command
            if let cmd = json["command"] as? String, !cmd.isEmpty {
                DispatchQueue.main.async {
                    self.handleIncomingCommand(with: json)
                }
                return
            }

            guard let type = json["messageType"] as? Int else { return }
            
            if self.isDuplicateMessage(json) { return }
           
            // Text message
            if type == 1 || type == 10 {
                await store.addTextMessage(json)
            }
            // Post Media message
            else if (6...9).contains(type) {
                await store.addPostMedia(json: json, msgType: type)
            }
            // Media message
            else {
                let msgid = "\(json["id"] ?? "")"
                let replyToId = "\(json["replyToId"] ?? "")"
                let extensionStr = "\(json["extension"] ?? "")"
                let message = "\(json["message"] ?? "")"
                guard let data = Data(base64Encoded: message) else { return }
                
                await store.addMedia(msgid: msgid, replyToId: replyToId, data: data, extensionStr: extensionStr, msgType: type)
            }

        } catch {
            print("Decrypt error: \(error.localizedDescription)")
        }
    }

    
    
    private func normalizeId(_ id: String) -> String {
        return id.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func isDuplicateMessage(_ json: [String: Any]) -> Bool {

        // Extract messageId safely
        let messageId = json["id"] as? String ?? UUID().uuidString

        // Extract senderId
        let senderId = json["senderId"] as? String ?? ""

        // Check self-message
        if normalizeId(senderId) == normalizeId(String(Store.userDetails?.id ?? 0)) {
            print("Skipped: self message")
            return true
        }

        // Check in-memory duplicates
        if self.messageEntity.contains(where: { $0.id == messageId }) {
            print("Skipped: already in memory list")
            return true
        }

        // Check DB duplicates
        if CoreDataHelper.shared.hasMessage(withId: messageId) {
            print("Skipped: already in DB")
            return true
        }

        return false
    }
    
}
