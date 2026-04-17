//
//  GroupChatVC+SendReceive.swift
//  TapTap
//
//  Created by cqlm2 on 27/10/25.
//

import Foundation
import UIKit

extension GroupChatVC {
    
    func saveGroupMessage(with data: GroupChatMessageModel) {
        let isSentByMe = (data.senderId == String(Store.userDetails?.id ?? 0))
        CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: data.id, senderId: data.senderId, senderName: data.senderName, senderImage: data.senderImage, groupId: data.groupId, text: data.message, isSentByMe: isSentByMe, msgType: data.messageType, timestamp: data.timestamp, replyToId: data.replyToId) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            DispatchQueue.main.async {
                if !isSentByMe {
                    self.playSendMsgSound()
                }
                
                self.messageEntity.append(newMessage)
            }
        }
    }
    
    func sendMailBox(innerJson: [String: Any]) {
        guard
            let groupMembers = self.viewModel.groupDetailBody?.groupmembers,
            let groupId = self.groupId,
            !groupMembers.isEmpty
        else { return }
        
        let offlinePeers = GroupWebRtcManager.shared.getOfflinePeers(
            allMembers: groupMembers,
            myUserId: self.myUserId
        )
        
        print("OfflinePeers:", offlinePeers.map { $0.username })
        guard !offlinePeers.isEmpty else { return }
        
        do {
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message
            let encryptedData = try GroupWebRtcManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            // Derive all recipient PKs
            let recipientPkString = offlinePeers
                .map { GroupWebRtcManager.shared.deriveRecipientPkBase64(
                    userId: "\($0.userID ?? 0)",
                    groupId: String(groupId)
                )}.joined(separator: ",")
            
            print("Mailbox JSON -> recipientPK=\(recipientPkString), topic=chat")
            
            //  API call
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString,topic: "group_chat",ciphertextBlob: base64Cipher, messageType: 1, sendPush: true)
            
            
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
    }

    
    func sendMailBoxMedia(msg: GroupChatMessageModel, fileData: Data, extensionStr: String, messageType: Int) {
        guard
            let groupMembers = self.viewModel.groupDetailBody?.groupmembers,
            let groupId = self.groupId,
            !groupMembers.isEmpty
        else { return }
        
        let offlinePeers = GroupWebRtcManager.shared.newGetOfflinePeers(
            allMembers: groupMembers,
            myUserId: self.myUserId
        )
        
        let innerJson: [String: Any] = ["id": msg.id, "groupId": msg.groupId, "senderId": msg.senderId, "senderName": msg.senderName, "senderImage": msg.senderImage, "receiverId": 0, "messageType": msg.messageType, "message": fileData.base64EncodedString(), "extension": extensionStr, "isForword": 0, "isChunk": 0, "timestamp": msg.timestamp, "replyToId": msg.replyToId]
        
         print("OfflinePeers:", offlinePeers.map { $0.username })
        guard !offlinePeers.isEmpty else { return }
        
        do {
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message (assuming encryptMessage handles sharedKey internally)
            let encryptedData = try GroupWebRtcManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            // Derive all recipient PKs
            let recipientPkString = offlinePeers
                .map { GroupWebRtcManager.shared.deriveRecipientPkBase64(
                    userId: String($0.userID ?? 0),
                    groupId: String(groupId)
                )}.joined(separator: ",")
            
            print("Mailbox JSON -> recipientPK=\(recipientPkString), topic=chat")
            
            //  API call
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString,topic: "group_chat",ciphertextBlob: base64Cipher, messageType: messageType, sendPush: true)
            
           
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
    }
    
//    func handleIncomingMailBox(mailboxItem: [MailboxItem]?) {
//        guard let items = mailboxItem, !items.isEmpty else { return }
//
//        // Process mailbox on background queue (non-blocking)
//        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
//            guard let self = self else { return }
//            
//            var idsToDelete: [String] = []
//
//            for (index, item) in items.enumerated() {
//                guard let cipher = item.ciphertextBlob,
//                      let encryptedData = Data(base64Encoded: cipher) else {
//                    continue
//                }
//
//                do {
//                    // Heavy decrypt on background
//                    let decrypted = try GroupWebRtcManager.shared.decryptMessage(encryptedData)
//
//                    guard let json = try JSONSerialization.jsonObject(with: decrypted, options: []) as? [String: Any] else {
//                        continue
//                    }
//
//                    idsToDelete.append(item.id ?? "")
//
//                    // COMMAND messages (background-safe)
//                    if let cmd = json["command"] as? String, !cmd.isEmpty {
//                        DispatchQueue.main.async {
//                            self.handleGroupCommand(with: json)
//                        }
//                        continue
//                    }
//
//                    // NORMAL message
//                    guard let type = json["messageType"] as? Int else { continue }
//
//                    if self.isDuplicateMessage(json) {
//                        continue
//                    }
//                    
//                    if type == 1 {
//                        // TEXT MESSAGE
//                        if let model = GroupChatMessageModel.from(dict: json) {
//                            DispatchQueue.main.async {
//                                self.saveGroupMessage(with: model)
//                            }
//                        }
//                    } else {
//                        // MEDIA MESSAGE
//                        let message = "\(json["message"] ?? "")"
//                        guard let data = Data(base64Encoded: message) else { continue }
//
//                        // Offload heavy file-writing to background
//                        self.processIncomingMedia(json: json, fileData: data, type: type)
//                    }
//
//                } catch {
//                    print("Decrypt error on item \(index): \(error.localizedDescription)")
//                    continue
//                }
//            }
//
//            // Delete items from Mailbox ON MAIN QUEUE
//            if !idsToDelete.isEmpty {
//                DispatchQueue.main.async {
//                   let recipientPk =  GroupWebRtcManager.shared.deriveRecipientPkBase64(
//                    userId: String(Store.userDetails?.id ?? 0),
//                        groupId: String(self.groupId ?? 0)
//                    )
//                    self.mailBoxVM.deleteMailBoxAPI(ids: idsToDelete, recipientPk: recipientPk)
//                }
//            }
//        }
//    }

    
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
            let textMessages = await store.groupTextMessages
            let mediaMessages = await store.groupMediaMessages

            // Save text messages on main thread
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                for msg in textMessages {
                    self.saveGroupMessage(with: msg)
                }
            }

            // Save media messages on background
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                for media in mediaMessages {
                    self.processIncomingMedia(json: media.json, fileData: media.data, type: media.type)
                }
            }


            // Delete mailbox items
            if !idsToDelete.isEmpty {
                let recipientPk = GroupWebRtcManager.shared.deriveRecipientPkBase64(
                    userId: String(Store.userDetails?.id ?? 0),
                    groupId: String(self.groupId ?? 0)
                )

                DispatchQueue.main.async { [weak self] in
                    self?.mailBoxVM.deleteMailBoxAPI(ids: idsToDelete, recipientPk: recipientPk)
                }
            }
        }
    }

    
    
    private func processSingleMailboxItem(_ item: MailboxItem, store: MailboxProcessingStore) async {

        guard let cipher = item.ciphertextBlob,
              let encryptedData = Data(base64Encoded: cipher) else { return }

        do {
            let decrypted = try GroupWebRtcManager.shared.decryptMessage(encryptedData)

            guard let json = try JSONSerialization.jsonObject(with: decrypted, options: []) as? [String: Any] else { return }

            // Add to delete queue
            await store.addDeleteId(item.id ?? "")

            // Command
            if let cmd = json["command"] as? String, !cmd.isEmpty {
                DispatchQueue.main.async {
                    self.handleGroupCommand(with: json)
                }
                return
            }

            guard let type = json["messageType"] as? Int else { return }

            if self.isDuplicateMessage(json) { return }

            // Text message
            if type == 1 {
                if let model = GroupChatMessageModel.from(dict: json) {
                    await store.addGroupTextMessage(model)
                }
            }
            // Media message
            else {
                let message = "\(json["message"] ?? "")"
                guard let data = Data(base64Encoded: message) else { return }
                await store.addGroupMedia(json: json, data: data, type: type)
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
        if CoreDataHelper.shared.hasGroupMessage(withId: messageId) {
            print("Skipped: already in DB")
            return true
        }

        return false
    }

    
    
    private func processIncomingMedia(json: [String: Any], fileData: Data, type: Int) {

        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }

            let gid = "\(json["groupId"] ?? "")"
            let mid = "\(json["id"] ?? "")"
            let reply = "\(json["replyToId"] ?? "")"
            let sid = "\(json["senderId"] ?? "")"
            let sname = "\(json["senderName"] ?? "")"
            let simg = "\(json["senderImage"] ?? "")"

            switch type {

            case 2: // IMAGE
                DispatchQueue.main.async {
                    self.handleIncomingImage(imageData: fileData, groupID: gid, msgId: mid, replyToId: reply, senderId: sid, senderName: sname, senderImage: simg)
                }

            case 3: // VIDEO
                DispatchQueue.main.async {
                    self.handleIncomingVideo(videoData: fileData, groupID: gid, msgId: mid, replyToId: reply, senderId: sid, senderName: sname, senderImage: simg)
                }

            case 4: // AUDIO
                DispatchQueue.main.async {
                    self.handleIncomingAudio(audioData: fileData, groupID: gid, msgId: mid, replyToId: reply, senderId: sid, senderName: sname, senderImage: simg)
                }

            case 5: // PDF
                DispatchQueue.main.async {
                    self.handleIncomingPDF(docData: fileData, groupID: gid, msgId: mid, replyToId: reply, senderId: sid, senderName: sname, senderImage: simg)
                }

            default:
                print("Unknown media type:", type)
            }
        }
    }

    
    func handleGroupCommand(with json: [String: Any]) {
        guard let command = json["command"] as? String, let groupId = json["groupId"] as? String, groupId == String(self.groupId ?? 0) else { return }
        
        switch command {
            
        case "file_update":
            self.getMailBoxList()
        case "reaction_update":
            self.handleRemoteReaction(with: json)
        case "delete_message":
            self.handleRemoteDeleteMsg(with: json)
        case "edit_message":
            self.handleRemoteEditMsg(with: json)
        case "pin_message":
            self.handleRemotePinMsg(with: json)
        default:
            break
        }
    }

    
    func handleRemoteReaction(with json: [String: Any]) {
        guard let fromUser = json["senderId"] as? String, let targetId = json["targetId"] as? String, let emoji = json["emoji"] as? String, fromUser != String(Store.userDetails?.id ?? 0) else { return }
        
        guard let dataObj = self.messageEntity.first(where: {$0.id == targetId}) else { return }
        let reactionJson = putReaction(json: dataObj.reactions ?? "", userId: fromUser, emoji: emoji)
        
        CoreDataHelper.shared.reactionOnGroupMessage(msgId: targetId, reaction: reactionJson) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                        self.messageEntity[index].reactions = reactionJson
                        let indexPath = IndexPath(row: index, section: 0)
                        self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                    }
                }
            }
        }
        
    }
    
    
    func handleRemoteDeleteMsg(with json: [String: Any]) {
        guard let fromUser = json["senderId"] as? String, let targetId = json["targetId"] as? String, fromUser != String(Store.userDetails?.id ?? 0) else { return }
        
        if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
            self.messageEntity.remove(at: index)
        }
        
        self.pinnedMsgEntity.removeAll(where: {$0.id == targetId})
        CoreDataHelper.shared.deleteSingleGroupMessage(withId: targetId)
    }
    
    func handleRemoteEditMsg(with json: [String: Any]) {
        guard let newText = json["newText"] as? String, let targetId = json["targetId"] as? String else { return } // update text message message
        CoreDataHelper.shared.editGroupTextMessage(msgId: targetId, newText: newText) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                        self.messageEntity[index].message = newText
                        let indexPath = IndexPath(row: index, section: 0)
                        self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                    }
                    
                    if let index = self.pinnedMsgEntity.firstIndex(where: {$0.id == targetId}) {
                        self.pinnedMsgEntity[index].message = newText
                        let indexPath = IndexPath(row: index, section: 0)
                        self.pinMsgTblVw.reloadRows(at: [indexPath], with: .none)
                    }
                    
                }
            }
        }
    }
    
    func handleRemotePinMsg(with json: [String: Any]) {
        guard let isPinned = json["isPinned"] as? Bool, let targetId = json["targetId"] as? String else { return }
        let pinnedAt = json["pinnedAt"] as? Int64 ?? Int64(Date().timeIntervalSince1970)
        
        let pinnedMessages = self.messageEntity.filter { $0.isPinned }
        if isPinned {
            if pinnedMessages.count >= 3 {
                if let oldest = pinnedMessages.min(by: { $0.pinnedTimeStamp < $1.pinnedTimeStamp }),
                   let oldestId = oldest.id {
                    CoreDataHelper.shared.pinGroupMessage(msgId: oldestId, isPinned: false, timeStamp: 0) { success in
                        if success {
                            DispatchQueue.main.async {
                                if let oldIndex = self.messageEntity.firstIndex(where: { $0.id == oldestId }) {
                                    self.messageEntity[oldIndex].isPinned = false
                                    let oldIndexPath = IndexPath(row: oldIndex, section: 0)
                                    self.groupChatTV.reloadRows(at: [oldIndexPath], with: .none)
                                }
                                self.pinnedMsgEntity.removeAll(where: { $0.id == oldestId })
                            }
                        }
                    }
                }
            }
            CoreDataHelper.shared.pinGroupMessage(msgId: targetId, isPinned: true, timeStamp: pinnedAt) { success in
                if success {
                    DispatchQueue.main.async {
                        if let index = self.messageEntity.firstIndex(where: { $0.id == targetId }) {
                            self.messageEntity[index].isPinned = true
                            let indexPath = IndexPath(row: index, section: 0)
                            self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                        }
                        if let pinnedMsg = self.messageEntity.first(where: { $0.id == targetId }) {
                            self.pinnedMsgEntity.append(pinnedMsg)
                        }
                    }
                }
            }
            
        } else {
            CoreDataHelper.shared.pinGroupMessage(msgId: targetId, isPinned: false, timeStamp: 0) { success in
                if success {
                    DispatchQueue.main.async {
                        if let index = self.messageEntity.firstIndex(where: { $0.id == targetId }) {
                            self.messageEntity[index].isPinned = false
                            let indexPath = IndexPath(row: index, section: 0)
                            self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                        }
                        self.pinnedMsgEntity.removeAll(where: { $0.id == targetId })
                    }
                }
            }
        }
    }
    
    func handleReceivedFile(groupID: String, messageId: String, replyToId: String, data: Data, messageType: Int, senderId: String, senderName: String, senderImage: String) {
        
        DispatchQueue.main.async {
            switch messageType {
            case 2: // Image
                print("Image received")
                self.handleIncomingImage(imageData: data, groupID: groupID, msgId: messageId, replyToId: replyToId, senderId: senderId, senderName: senderName, senderImage: senderImage)
            case 3: // Video
                print("Video received")
                self.handleIncomingVideo(videoData: data, groupID: groupID, msgId: messageId, replyToId: replyToId, senderId: senderId, senderName: senderName, senderImage: senderImage)
            case 4: // Audio
                print("Audio received")
                self.handleIncomingAudio(audioData: data, groupID: groupID, msgId: messageId, replyToId: replyToId, senderId: senderId, senderName: senderName, senderImage: senderImage)
            case 5: // PDF
                print("PDF received")
                self.handleIncomingPDF(docData: data, groupID: groupID, msgId: messageId, replyToId: replyToId, senderId: senderId, senderName: senderName, senderImage: senderImage)
            default:
                print("Unknown file type: \(messageType)")
            }
        }
        
    }
    
    func handleIncomingVideo(videoData: Data, groupID: String, msgId: String, replyToId: String, senderId: String, senderName: String, senderImage: String) {
        
        guard let fileName = VideoHelper.saveVideo(data: videoData) else { return }
        
        CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: msgId, senderId: senderId, senderName: senderName, senderImage: senderImage, groupId: groupID, text: "\u{25B6} Video", isSentByMe: false, msgType: ChatMessageType.video.rawValue, timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,groupVideo: fileName,groupMediaType: ChatMediaMsgType.video.rawValue) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            DispatchQueue.main.async {
                self.playSendMsgSound()
                self.messageEntity.append(newMessage)
            }
        }
    }
    
    
    func handleIncomingImage(imageData: Data, groupID: String, msgId: String, replyToId: String, senderId: String, senderName: String, senderImage: String) {
        
        CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: msgId, senderId: senderId, senderName: senderName, senderImage: senderImage, groupId: groupID, text: "\u{2B12} Photo", isSentByMe: false, msgType: ChatMessageType.image.rawValue, timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,groupImage: imageData,groupMediaType: ChatMediaMsgType.image.rawValue) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            DispatchQueue.main.async {
                self.playSendMsgSound()
                self.messageEntity.append(newMessage)
            }
        }
    }
    
    
    func handleIncomingPDF(docData: Data, groupID: String, msgId: String, replyToId: String, senderId: String, senderName: String, senderImage: String) {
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
            
            //  Save *only fileName* in Core Data
            CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: msgId, senderId: senderId, senderName: senderName, senderImage: senderImage, groupId: groupID, text: fileName, isSentByMe: false, msgType: ChatMessageType.pdf.rawValue, timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,groupDocument: fileName,groupMediaType: ChatMediaMsgType.pdf.rawValue) { [weak self] newMessage in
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
    
    func handleIncomingAudio(audioData: Data, groupID: String, msgId: String, replyToId: String, senderId: String, senderName: String, senderImage: String) {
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
            
            //Store only filename
            CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: msgId, senderId: senderId, senderName: senderName, senderImage: senderImage, groupId: groupID, text: fileName, isSentByMe: false, msgType: ChatMessageType.audio.rawValue, timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToId,groupAudio: fileName,groupMediaType: ChatMediaMsgType.audio.rawValue) { [weak self] newMessage in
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

    
}

extension GroupChatVC {
    
    func editTextMessage(with data: GroupMessageEntity,newText: String) {
        
        guard let targetId = data.id, let groupId = self.groupId, groupId != 0 else { return }
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        self.isMsgEdit = false
        self.msgEditObj = nil
        self.replyVw.isHidden = true
        self.msgTextView.text = ""
        
        let controlJson: [String: Any] = ["command": "edit_message", "targetId": targetId, "newText": newText, "groupId": String(groupId), "senderId": String(Store.userDetails?.id ?? 0), "timestamp": timeStammp]
        
        self.sendMailBox(innerJson: controlJson)
        let _ = GroupWebRtcManager.shared.sendControlBroadcast(innerJson: controlJson)
        
        CoreDataHelper.shared.editGroupTextMessage(msgId: targetId, newText: newText) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                        self.messageEntity[index].message = newText
                        let indexPath = IndexPath(row: index, section: 0)
                        self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                    }
                    
                    if let index = self.pinnedMsgEntity.firstIndex(where: {$0.id == targetId}) {
                        self.pinnedMsgEntity[index].message = newText
                        let indexPath = IndexPath(row: index, section: 0)
                        self.pinMsgTblVw.reloadRows(at: [indexPath], with: .none)
                    }
                }
            }
        }
    }
    
    func reactionOnMessage(with data: GroupMessageEntity,reaction: String) {
        
        guard let targetId = data.id, let groupId = self.groupId, groupId != 0 else { return }
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        
        let controlJson: [String: Any] = ["command": "reaction_update", "targetId": targetId, "emoji": reaction, "groupId": String(groupId), "senderId": String(Store.userDetails?.id ?? 0), "timestamp": timeStammp ]
        
        let _ = GroupWebRtcManager.shared.sendControlBroadcast(innerJson: controlJson)
        self.sendMailBox(innerJson: controlJson)
        
        let reactionJson = putReaction(json: data.reactions ?? "", userId: String(Store.userDetails?.id ?? 0), emoji: reaction)
        
        CoreDataHelper.shared.reactionOnGroupMessage(msgId: targetId, reaction: reactionJson) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
                        self.messageEntity[index].reactions = reactionJson
                        let indexPath = IndexPath(row: index, section: 0)
                        self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                    }
                }
            }
        }
    }
    
}

actor MailboxProcessingStore {
    private(set) var idsToDelete: [String] = []
    private(set) var groupTextMessages: [GroupChatMessageModel] = []
    private(set) var textMessages: [[String: Any]] = [[:]]
    private(set) var groupMediaMessages: [(json: [String: Any], data: Data, type: Int)] = []
    private(set) var mediaMessages: [(msgid: String, replyToId: String, data: Data, extensionStr: String, msgType: Int)] = []
    
    private(set) var postMediaMessages: [(json: [String: Any], msgType: Int)] = []
    
    func addDeleteId(_ id: String) {
        idsToDelete.append(id)
    }
    
    func addGroupTextMessage(_ msg: GroupChatMessageModel) {
        groupTextMessages.append(msg)
    }
    
    func addTextMessage(_ msg: [String: Any]) {
        textMessages.append(msg)
    }
    
    func addGroupMedia(json: [String: Any], data: Data, type: Int) {
        groupMediaMessages.append((json, data, type))
    }
    
    func addMedia(msgid: String, replyToId: String, data: Data, extensionStr: String, msgType: Int) {
        mediaMessages.append((msgid, replyToId, data, extensionStr, msgType))
    }
    
    func addPostMedia(json: [String: Any], msgType: Int) {
        postMediaMessages.append((json, msgType))
    }
    
}
