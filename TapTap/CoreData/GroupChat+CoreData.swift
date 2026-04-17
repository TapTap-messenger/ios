//
//  GroupChat+CoreData.swift
//  TapTap
//
//  Created by cqlm2 on 24/10/25.
//

import Foundation
import CoreData

extension CoreDataHelper {
    
    // MARK: - Fetch Group Messages
    func fetchGroupMessages(for groupId: String) -> [GroupMessageEntity] {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "groupId == %@", groupId)
        request.sortDescriptors = [NSSortDescriptor(key: #keyPath(GroupMessageEntity.timestamp), ascending: true)]
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch Group messages error: \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - Group Messages
    func backgroundSaveGroupMessage(msgId: String, senderId: String, senderName: String, senderImage: String, groupId: String, text: String, isSentByMe: Bool, msgType: Int, timestamp: Int64, replyToId: String, groupImage: Data? = nil, groupVideo: String? = nil, groupDocument: String? = nil, groupAudio: String? = nil, groupMediaType: Int16? = nil, completion: @escaping (GroupMessageEntity?) -> Void) {
        
        backgroundContext.perform { [weak self] in
            guard let self = self else { return }
     
            
            // Create message
            let message = GroupMessageEntity(context: self.backgroundContext)
            message.id = msgId
            message.messageType = Int16(msgType)
            message.groupId = groupId
            message.senderId = senderId
            message.senderName = senderName
            message.senderImage = senderImage
            message.message = text
            message.timestamp = timestamp
            message.isFromCurrentUser = isSentByMe
            message.replyToId = replyToId
            
            if let media = groupImage, let mediaType = groupMediaType { // for image
                message.groupImage = media
                message.groupMediaType = mediaType
            }
            
            
            if let videoURL = groupVideo, let mediaType = groupMediaType { // for video
                message.groupVideo = videoURL
                message.groupMediaType = mediaType
            }
            
            if let audioURL = groupAudio, let mediaType = groupMediaType { // for audio
                message.groupAudio = audioURL
                message.groupMediaType = mediaType
            }
            
            if let docURL = groupDocument,let mediaType = groupMediaType { // for pdf doc
                message.groupDocument = docURL
                message.groupMediaType = mediaType
            }
            
            do {
                try self.backgroundContext.save()
                
                // Fetch main context version safely
                self.viewContext.perform {
                    let mainContextMessage = self.viewContext.object(with: message.objectID) as? GroupMessageEntity
                    completion(mainContextMessage)
                }
                
            } catch {
                print("Background save error: \(error.localizedDescription)")
                DispatchQueue.main.async { completion(nil) }
            }
        }
    }
    
    // MARK: - Clear Group Chat
    func clearGroupChat(forGroupId groupId: String, completion: @escaping ((Bool) -> Void)) {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = GroupMessageEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "groupId == %@", groupId)
        
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try viewContext.execute(deleteRequest)
            try viewContext.save()
            DispatchQueue.main.async { completion(true) }
        } catch {
            print("Failed to delete messages for groupId \(groupId): \(error.localizedDescription)")
            DispatchQueue.main.async { completion(false) }
        }
    }
    
    // MARK: - Get Single Group Message
    func getSingleGroupMessage(by msgId: String) -> GroupMessageEntity? {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Failed to fetch message with id \(msgId): \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Get Last Group Message
    func fetchLastGroupMessage(for groupId: String) -> GroupMessageEntity? {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "groupId == %@", groupId)
        request.sortDescriptors = [
            NSSortDescriptor(key: #keyPath(GroupMessageEntity.timestamp), ascending: false)
        ]
        request.fetchLimit = 1

        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Fetch last group message error: \(error.localizedDescription)")
            return nil
        }
    }

    
    func hasGroupMessage(withId id: String) -> Bool {
        let request: NSFetchRequest<NSFetchRequestResult> = GroupMessageEntity.fetchRequest()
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

    
    // MARK: - Reaction on group message
    func reactionOnGroupMessage(msgId: String, reaction: String, completion: @escaping ((Bool) -> Void)) {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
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
    
    // MARK: - Object deletion for single message
    func deleteSingleGroupMessage(withId messageId: String) {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", messageId)
        request.fetchLimit = 1

        do {
            if let message = try viewContext.fetch(request).first {
                viewContext.delete(message)
                try viewContext.save()
            } else {
                print("No GroupMessageEntity found for id: \(messageId)")
            }
        } catch {
            print("Failed to delete message with id \(messageId): \(error.localizedDescription)")
        }
    }

    // MARK: - Delete older group message
    func deleteGroupMessagesOlderThan(groupId: String, cutoffTime: Int64) {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = GroupMessageEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "groupId == %@ AND timestamp < %lld", groupId, cutoffTime)

        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        deleteRequest.resultType = .resultTypeObjectIDs

        do {
            let result = try viewContext.execute(deleteRequest) as? NSBatchDeleteResult
            if let objectIDs = result?.result as? [NSManagedObjectID] {
                let changes = [NSDeletedObjectsKey: objectIDs]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [viewContext])
            }
        } catch {
            print("Batch delete failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Edit group text message
    func editGroupTextMessage(msgId: String, newText: String, completion: @escaping ((Bool) -> Void)) {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            if let message = try viewContext.fetch(request).first {
                message.message = newText
                try viewContext.save()
                DispatchQueue.main.async { completion(true) }
            }
        } catch {
            print(" Failed to update message text:", error.localizedDescription)
            DispatchQueue.main.async { completion(false) }
        }
    }
    
    // MARK: - Pin group message
    func pinGroupMessage(msgId: String, isPinned: Bool, timeStamp: Int64, completion: @escaping ((Bool) -> Void)) {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", msgId)
        request.fetchLimit = 1

        do {
            if let message = try viewContext.fetch(request).first {
                message.pinnedTimeStamp = timeStamp
                message.isPinned = isPinned
                try viewContext.save()
                DispatchQueue.main.async { completion(true) }
            }
        } catch {
            print("Failed to pin message:", error.localizedDescription)
            DispatchQueue.main.async { completion(false) }
        }
    }
    
    // MARK: - Fetch group media
    func fetchGroupMedia(for groupId: String, messageTypes: [Int]) -> [GroupMessageEntity] {
        let request: NSFetchRequest<GroupMessageEntity> = GroupMessageEntity.fetchRequest()
        
        // Build predicates
        let groupPredicate = NSPredicate(format: "groupId == %@", groupId)
        let typePredicate = NSPredicate(format: "messageType IN %@", messageTypes)
        
        // Combine both predicates
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [groupPredicate, typePredicate])
        
        // Sort by timestamp
        request.sortDescriptors = [NSSortDescriptor(key: #keyPath(GroupMessageEntity.timestamp), ascending: false)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch messages error:", error.localizedDescription)
            return []
        }
    }
    
    
}

