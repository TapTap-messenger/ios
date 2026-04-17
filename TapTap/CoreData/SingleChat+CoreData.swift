//
//  SingleChat+CoreData.swift
//  TapTap
//
//  Created by cqlm2 on 22/10/25.
//

import Foundation
import CoreData

extension CoreDataHelper {
    
    // MARK: - Users
    func fetchUsers(for currentUserId: String) -> [UserEntity] {
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "ownerId == %@", currentUserId)
        request.sortDescriptors = [
                NSSortDescriptor(key: #keyPath(UserEntity.isPinned), ascending: false),
                NSSortDescriptor(key: #keyPath(UserEntity.lastMessageDate), ascending: false)
            ]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch users error: \(error.localizedDescription)")
            return []
        }
    }
    
    func pinUserChat(for roomId: String, pinStatus: Int16, completion: @escaping (Bool) -> Void) {
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        
        do {
            let users = try viewContext.fetch(fetchRequest)
            
            if pinStatus == 1 {
                // Pin this chat and unpin all others
                for user in users {
                    user.isPinned = (user.roomId == roomId) ? 1 : 0
                }
                
            } else {
                // Unpin only this chat
                if let user = users.first(where: { $0.roomId == roomId }) {
                    user.isPinned = 0
                } else {
                    print(" No user found for roomId: \(roomId)")
                }
            }
            
            try viewContext.save()
            DispatchQueue.main.async { completion(true) }
            
        } catch {
            print("Failed to update pinned chat for roomId \(roomId): \(error.localizedDescription)")
            DispatchQueue.main.async { completion(false) }
        }
    }


    func translateUserChat(for roomId: String, isTranslator: Int16, completion: @escaping (Bool) -> Void) {
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "roomId == %@", roomId)
        request.fetchLimit = 1
        
        do {
            if let chat = try viewContext.fetch(request).first {
                chat.isTranslator = isTranslator
                try viewContext.save()
                DispatchQueue.main.async { completion(true) }
            } else {
                DispatchQueue.main.async { completion(false) }
            }
        } catch {
            print(" Failed to update isTranslator:", error.localizedDescription)
            DispatchQueue.main.async { completion(false) }
        }
    }

    
    
    func deleteUserAndChats(for roomId: String, completion: @escaping (Bool) -> Void) {
        // Delete all messages for the roomId
        let chatFetch: NSFetchRequest<NSFetchRequestResult> = OneToOneChat.fetchRequest()
        chatFetch.predicate = NSPredicate(format: "roomId == %@", roomId)
        
        let chatDelete = NSBatchDeleteRequest(fetchRequest: chatFetch)
        chatDelete.resultType = .resultTypeObjectIDs

        // Delete the user associated with the same roomId
        let userFetch: NSFetchRequest<NSFetchRequestResult> = UserEntity.fetchRequest()
        userFetch.predicate = NSPredicate(format: "roomId == %@", roomId)
        
        let userDelete = NSBatchDeleteRequest(fetchRequest: userFetch)
        userDelete.resultType = .resultTypeObjectIDs

        do {
            // Execute chat delete
            if let chatResult = try viewContext.execute(chatDelete) as? NSBatchDeleteResult,
               let chatObjectIDs = chatResult.result as? [NSManagedObjectID] {
                let changes = [NSDeletedObjectsKey: chatObjectIDs]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [viewContext])
            }

            // Execute user delete
            if let userResult = try viewContext.execute(userDelete) as? NSBatchDeleteResult,
               let userObjectIDs = userResult.result as? [NSManagedObjectID] {
                let changes = [NSDeletedObjectsKey: userObjectIDs]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [viewContext])
            }

            try viewContext.save()
            DispatchQueue.main.async { completion(true) }

        } catch {
            print(" Error deleting user and chats for roomId \(roomId): \(error.localizedDescription)")
            DispatchQueue.main.async { completion(false) }
        }
    }

    
    // MARK: - View Context Fetch / Create
    func viewContextGetOrCreateUser(toUserID id: String, roomId: String, name: String, profileImage: String, lastMessage: String? = nil) -> UserEntity {
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "roomId == %@", roomId)
        request.fetchLimit = 1
        
        do {
            if let existingUser = try viewContext.fetch(request).first {
                existingUser.name = name
                existingUser.profileImage = profileImage
                if let _ = lastMessage {
                    existingUser.lastMessage = lastMessage
                    existingUser.lastMessageDate = Int64(Date().timeIntervalSince1970)
                }
                saveContext()
                return existingUser
            }
        } catch {
            print("Error fetching user: \(error.localizedDescription)")
        }
        
        let newUser = UserEntity(context: viewContext)
        newUser.id = id
        newUser.name = name
        newUser.ownerId = String(Store.userDetails?.id ?? 0)
        newUser.profileImage = profileImage
        newUser.roomId = roomId
        newUser.lastMessageDate = Int64(Date().timeIntervalSince1970)
        newUser.lastMessage = lastMessage
        saveContext()
        return newUser
    }
    
    // MARK: - Messages
    func backgroundSaveMessage(msgId: String, toUserID id: String, senderId: String, receiverId: String, userName: String, userImage: String, roomID: String, text: String, isSentByMe: Bool, msgType: Int, timestamp: Int64, replyToId: String, chatImage: Data? = nil, chatVideo: String? = nil, chatDocument: String? = nil, chatAudio: String? = nil, mediaPostUrl: String? = nil, chatMediaType: Int16? = nil, lastMessage: String? = nil, completion: @escaping (OneToOneChat?) -> Void) {
        
        backgroundContext.perform { [weak self] in
            guard let self = self else { return }
            
            // Fetch or create user in background
            let userRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
            userRequest.predicate = NSPredicate(format: "roomId == %@", roomID)
            userRequest.fetchLimit = 1
            
            let user: UserEntity
            if let fetchedUser = try? self.backgroundContext.fetch(userRequest).first {
                user = fetchedUser
                user.name = userName
                user.profileImage = userImage
            } else {
                let newUser = UserEntity(context: self.backgroundContext)
                newUser.id = id
                newUser.name = userName
                newUser.profileImage = userImage
                newUser.roomId = roomID
                newUser.ownerId = String(Store.userDetails?.id ?? 0)
                newUser.lastMessageDate = timestamp
                user = newUser
            }
            
            // Create message
            let message = OneToOneChat(context: self.backgroundContext)
            message.id = msgId
            message.messageType = Int16(msgType)
            message.roomId = roomID
            message.senderId = senderId
            message.receiverId = receiverId
            message.message = text
            message.timestamp = timestamp
            message.isFromCurrentUser = isSentByMe
            message.user = user
            message.replyToId = replyToId
            
            if let image = chatImage, let mediaType = chatMediaType { // for image
                message.chatImage = image
                message.chatMediaType = mediaType
            }
            
            if let videoURL = chatVideo, let mediaType = chatMediaType { // for video
                message.chatVideo = videoURL
                message.chatMediaType = mediaType
            }
            
            if let audioURL = chatAudio, let mediaType = chatMediaType { // for audio
                message.chatAudio = audioURL
                message.chatMediaType = mediaType
            }
            
            if let docURL = chatDocument, let mediaType = chatMediaType { // for pdf doc
                message.chatDocument = docURL
                message.chatMediaType = mediaType
            }
            
            if let postURL = mediaPostUrl, let mediaType = chatMediaType { // for pdf doc
                message.mediaPostUrl = postURL
                message.chatMediaType = mediaType
            }
            
            // Update last message
            user.lastMessage = lastMessage == nil ? text : (lastMessage ?? "-")
            user.lastMessageDate = timestamp
            
            do {
                try self.backgroundContext.save()
                
                // Fetch main context version safely
                self.viewContext.perform {
                    let mainContextMessage = self.viewContext.object(with: message.objectID) as? OneToOneChat
                   // print("mainContextMessage-----", mainContextMessage?.toDictionary() )
                    completion(mainContextMessage)
                }
                
            } catch {
                print("Background save error: \(error.localizedDescription)")
                DispatchQueue.main.async { completion(nil) }
            }
        }
    }
    
    // MARK: - Delete Messages for Specific Room
    func clearChat(forRoomId roomId: String, completion: @escaping ((Bool) -> Void)) {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = OneToOneChat.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "roomId == %@", roomId)
        
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try viewContext.execute(deleteRequest)
            try viewContext.save()
            
            let userFetch: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
            userFetch.predicate = NSPredicate(format: "roomId == %@", roomId)
            userFetch.fetchLimit = 1
            
            if let user = try viewContext.fetch(userFetch).first {
                user.lastMessage = "Tap to chat"
                user.lastMessageDate = Int64(Date().timeIntervalSince1970)
                try viewContext.save()
            } else {
                print("No user found for roomId: \(roomId)")
            }
            
            DispatchQueue.main.async { completion(true) }
        } catch {
            print("Failed to delete messages for roomId \(roomId): \(error.localizedDescription)")
            DispatchQueue.main.async { completion(false) }
        }
    }
    
    func viewContextFetchMessages(for user: UserEntity) -> [OneToOneChat] {
        let request: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        request.predicate = NSPredicate(format: "roomId == %@", user.roomId ?? "")
        request.sortDescriptors = [NSSortDescriptor(key: #keyPath(OneToOneChat.timestamp), ascending: true)]
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch messages error: \(error.localizedDescription)")
            return []
        }
    }
    
    
    func advanceSearchFetchMessages(for roomId: String, messageTypes: [Int]) -> [OneToOneChat] {
        let request: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        
        // Build predicates
        let roomPredicate = NSPredicate(format: "roomId == %@", roomId)
        let typePredicate = NSPredicate(format: "messageType IN %@", messageTypes)
        
        // Combine both predicates
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [roomPredicate, typePredicate])
        
        // Sort by timestamp
        request.sortDescriptors = [NSSortDescriptor(key: #keyPath(OneToOneChat.timestamp), ascending: false)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch messages error:", error.localizedDescription)
            return []
        }
    }


    
    func deleteSingleMessage(withId messageId: String, roomId: String) {
        let fetchRequest: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", messageId)
        fetchRequest.fetchLimit = 1
        
        do {
            if let messageToDelete = try viewContext.fetch(fetchRequest).first {
               let chatUser = messageToDelete.user
                
               viewContext.delete(messageToDelete)
                try viewContext.save()
                print("Deleted message with id \(messageId)")
                
                let remainingFetch: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
                remainingFetch.predicate = NSPredicate(format: "roomId == %@", roomId)
                remainingFetch.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
                remainingFetch.fetchLimit = 1
                
                let remainingMessages = try viewContext.fetch(remainingFetch)
                
                if let lastMessage = remainingMessages.first {
                   
                    chatUser?.lastMessage = lastMessage.message
                    chatUser?.lastMessageDate = lastMessage.timestamp
                } else {
                    
                    chatUser?.lastMessage = nil
                    chatUser?.lastMessageDate = 0
                    print("No messages left in this room — cleared lastMessage.")
                }
                
                try viewContext.save()
                
            } else {
                print("Message not found with id \(messageId)")
            }
        } catch {
            print("Failed to delete message with id \(messageId): \(error.localizedDescription)")
        }
    }


    func updateDeliveryStatus(msgId: String, deliveryStatus: Int) {
        let request: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            if let message = try viewContext.fetch(request).first {
                message.deliveryStatus = Int16(deliveryStatus)
                try viewContext.save()
               
            }
        } catch {
            print(" Failed to update message status:", error.localizedDescription)
           
        }
    }
    
    func editTextMessage(msgId: String, newText: String, completion: @escaping ((Bool) -> Void)) {
        let request: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            if let message = try viewContext.fetch(request).first {
                message.message = newText
                
                if let user = message.user {
                    if user.lastMessage == message.message {
                        user.lastMessage = newText
                    } else {
                        if user.lastMessageDate == message.timestamp {
                            user.lastMessage = newText
                        }
                    }
                }
                
                try viewContext.save()
                DispatchQueue.main.async { completion(true) }
            }
        } catch {
            print(" Failed to update message text:", error.localizedDescription)
            DispatchQueue.main.async { completion(false) }
        }
    }

    
    func reactionOnMessage(msgId: String, reaction: String, completion: @escaping ((Bool) -> Void)) {
        let request: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            if let message = try viewContext.fetch(request).first {
                message.reactions = reaction
                try viewContext.save()
                DispatchQueue.main.async { completion(true) }
            }
        } catch {
            print(" Failed to update message text:", error.localizedDescription)
            DispatchQueue.main.async { completion(false) }
        }
    }
    
    func getSingleMessage(by msgId: String) -> OneToOneChat? {
        let request: NSFetchRequest<OneToOneChat> = OneToOneChat.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Failed to fetch message with id \(msgId): \(error.localizedDescription)")
            return nil
        }
    }
    
    func hasMessage(withId id: String) -> Bool {
        let request: NSFetchRequest<NSFetchRequestResult> = OneToOneChat.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        request.fetchLimit = 1

        do {
            let count = try viewContext.count(for: request)
            return count > 0
        } catch {
            print("Error checking message id \(id): \(error.localizedDescription)")
            return false
        }
    }
    
}


extension NSManagedObject {
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        entity.attributesByName.keys.forEach {
            dict[$0] = value(forKey: $0)
        }
        return dict
    }
}
