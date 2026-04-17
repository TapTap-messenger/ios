//
//  CoreDataHelper.swift
//  TapTap
//
//  Created by cqlm2 on 01/10/25.
//

import UIKit
import CoreData

final class CoreDataHelper {
    
    static let shared = CoreDataHelper()
    
    let viewContext: NSManagedObjectContext
    let backgroundContext: NSManagedObjectContext
    
    private init() {
        let container = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        self.viewContext = container.viewContext
        self.viewContext.automaticallyMergesChangesFromParent = true
        self.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        self.backgroundContext = container.newBackgroundContext()
        self.backgroundContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        self.backgroundContext.automaticallyMergesChangesFromParent = true
    }
    
    // MARK: - Save Context (viewContext)
    func saveContext() {
        viewContext.performAndWait {
            guard viewContext.hasChanges else { return }
            do {
                try viewContext.save()
            } catch {
                print("Save context error: \(error.localizedDescription)")
            }
        }
    }
    
    func clearAllDataWithoutRestart() {
        autoreleasepool {
            let coordinator = viewContext.persistentStoreCoordinator
            let entities = coordinator?.managedObjectModel.entities ?? []
            let contexts = [viewContext, backgroundContext]

            viewContext.performAndWait {
                for entity in entities {
                    guard let name = entity.name else { continue }

                    let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: name)
                    let delete = NSBatchDeleteRequest(fetchRequest: fetch)
                    delete.resultType = .resultTypeObjectIDs

                    do {
                        let result = try viewContext.execute(delete) as? NSBatchDeleteResult
                        let objectIDs = result?.result as? [NSManagedObjectID] ?? []

                        NSManagedObjectContext.mergeChanges(
                            fromRemoteContextSave: [NSDeletedObjectsKey: objectIDs],
                            into: contexts
                        )
                    } catch {
                        print("❌ Delete failed for \(name): \(error)")
                    }
                }

                viewContext.reset()
                backgroundContext.reset()
            }
        }
    }

    
    func wipeAllDataWithoutRestart() {
        let container = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        let coordinator = container.persistentStoreCoordinator
        let stores = coordinator.persistentStores

        // 1️⃣ Reset contexts (VERY IMPORTANT)
        viewContext.performAndWait {
            viewContext.reset()
        }
        backgroundContext.performAndWait {
            backgroundContext.reset()
        }

        // 2️⃣ Remove & destroy stores
        for store in stores {
            if let url = store.url {
                do {
                    try coordinator.remove(store)
                    try coordinator.destroyPersistentStore(
                        at: url,
                        ofType: NSSQLiteStoreType,
                        options: nil
                    )
                } catch {
                    print("❌ Failed to destroy store:", error)
                }
            }
        }

        // 3️⃣ Re-add persistent store
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("❌ Failed to reload Core Data: \(error)")
            }
        }
    }

    

    func getCoreDataStorageSize() -> String? {
        // 1. Get the NSPersistentContainer
        let container = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        // 2. Find the SQLite store URL
        guard let storeURL = container.persistentStoreDescriptions.first?.url else {
            return nil
        }
        
        // 3. Get the file attributes
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: storeURL.path)
            if let fileSize = attributes[.size] as? UInt64 {
                // 4. Convert bytes to MB/KB
                let formatter = ByteCountFormatter()
                formatter.allowedUnits = .useAll
                formatter.countStyle = .file
                return formatter.string(fromByteCount: Int64(fileSize))
            }
        } catch {
            print("Error calculating file size: \(error)")
        }
        
        return nil
    }

   

    func storageSizeForEntity(
        entityName: String,
        context: NSManagedObjectContext
    ) -> Int64 {

        let request = NSFetchRequest<NSManagedObject>(entityName: entityName)
        request.returnsObjectsAsFaults = false

        var total: Int64 = 0

        do {
            let objects = try context.fetch(request)

            for obj in objects {
                for (key, attribute) in obj.entity.attributesByName {

                    let value = obj.value(forKey: key)

                    switch attribute.attributeType {

                    case .stringAttributeType:
                        if let str = value as? String {
                            total += Int64(str.lengthOfBytes(using: .utf8))
                        }

                    case .binaryDataAttributeType:
                        if let data = value as? Data {
                            total += Int64(data.count)
                        }

                    case .integer16AttributeType,
                         .integer32AttributeType,
                         .integer64AttributeType,
                         .booleanAttributeType,
                         .dateAttributeType,
                         .doubleAttributeType,
                         .floatAttributeType,
                         .decimalAttributeType:
                        if value != nil {
                            total += 8 // approximate primitive size
                        }

                    default:
                        break
                    }
                }
            }
        } catch {
            print("Error fetching entity \(entityName):", error)
        }

        return total
    }
    func storageForAllEntities() -> [String: Int64] {
        let container = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        let context = container.viewContext
        let model = context.persistentStoreCoordinator?.managedObjectModel

        var result: [String: Int64] = [:]

        model?.entities.forEach { entity in
            if let name = entity.name {
                let size = storageSizeForEntity(
                    entityName: name,
                    context: context
                )
                result[name] = size
            }
        }

        return result
    }

    
}
