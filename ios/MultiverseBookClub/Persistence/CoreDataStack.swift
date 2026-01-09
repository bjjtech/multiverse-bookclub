import Foundation
import CoreData

/// Manages the Core Data stack for persistent storage
class CoreDataStack {
    static let shared = CoreDataStack()

    private init() {
        setupNotificationHandling()
    }

    // MARK: - Core Data Stack

    /// The persistent container for the application
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MultiverseBookClub")

        // Configure the persistent store description
        let storeDescription = container.persistentStoreDescriptions.first

        // Enable persistent history tracking for sync
        storeDescription?.setOption(true as NSNumber,
                                   forKey: NSPersistentHistoryTrackingKey)
        storeDescription?.setOption(true as NSNumber,
                                   forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)

        // Enable lightweight migration
        storeDescription?.shouldMigrateStoreAutomatically = true
        storeDescription?.shouldInferMappingModelAutomatically = true

        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                // In production, handle this error appropriately
                // For now, we'll log it
                print("❌ Core Data error: \(error), \(error.userInfo)")
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }

        // Set up automatic merging of changes from parent
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        return container
    }()

    /// Main view context for UI operations (main thread)
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    /// Creates a new background context for batch operations
    func newBackgroundContext() -> NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }

    // MARK: - Core Data Saving

    /// Saves the view context if it has changes
    func saveContext() {
        saveContext(viewContext)
    }

    /// Saves a specific context if it has changes
    func saveContext(_ context: NSManagedObjectContext) {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("❌ Error saving context: \(nsError), \(nsError.userInfo)")
                // In production, handle this appropriately
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }

    /// Performs a batch save operation on a background context
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        persistentContainer.performBackgroundTask { context in
            block(context)
            if context.hasChanges {
                do {
                    try context.save()
                } catch {
                    print("❌ Error saving background context: \(error)")
                }
            }
        }
    }

    // MARK: - Notification Handling

    private func setupNotificationHandling() {
        // Listen for remote changes from iCloud
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(storeRemoteChange(_:)),
            name: .NSPersistentStoreRemoteChange,
            object: nil
        )
    }

    @objc private func storeRemoteChange(_ notification: Notification) {
        // Handle remote changes from iCloud/CloudKit
        viewContext.perform {
            // The view context will automatically merge changes
            // due to automaticallyMergesChangesFromParent = true
        }
    }

    // MARK: - Migration Support

    /// Checks if migration is needed
    func requiresMigration(at storeURL: URL) -> Bool {
        guard let metadata = try? NSPersistentStoreCoordinator.metadataForPersistentStore(
            ofType: NSSQLiteStoreType,
            at: storeURL,
            options: nil
        ) else {
            return false
        }

        return !persistentContainer.managedObjectModel.isConfiguration(
            withName: nil,
            compatibleWithStoreMetadata: metadata
        )
    }

    // MARK: - Cleanup

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
