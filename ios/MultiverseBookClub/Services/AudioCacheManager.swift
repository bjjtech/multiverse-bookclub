import Foundation
import CoreData

/// Manages local audio cache with LRU cleanup
class AudioCacheManager {

    // MARK: - Singleton

    static let shared = AudioCacheManager()

    // MARK: - Properties

    private let fileManager = FileManager.default
    private let coreDataStack = CoreDataStack.shared

    /// Maximum cache size in bytes (default 500MB)
    private var maxCacheSize: Int64 = 500 * 1024 * 1024

    /// Cache directory URL
    private lazy var cacheDirectory: URL = {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        let cacheDir = paths[0].appendingPathComponent("AudioCache", isDirectory: true)

        // Create directory if it doesn't exist
        try? fileManager.createDirectory(at: cacheDir, withIntermediateDirectories: true)

        return cacheDir
    }()

    // MARK: - Initialization

    private init() {
        setupCacheDirectory()
    }

    // MARK: - Setup

    private func setupCacheDirectory() {
        // Ensure cache directory exists
        if !fileManager.fileExists(atPath: cacheDirectory.path) {
            try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        }

        // Mark directory to not be backed up to iCloud
        var url = cacheDirectory
        var resourceValues = URLResourceValues()
        resourceValues.isExcludedFromBackup = true
        try? url.setResourceValues(resourceValues)
    }

    // MARK: - Cache Key Generation

    /// Generate cache key for audio segment
    func cacheKey(paragraphId: UUID, voiceId: String, speed: Float) -> String {
        return "\(paragraphId.uuidString)_\(voiceId)_\(String(format: "%.1f", speed))"
    }

    /// Get file path for cache key
    func filePath(for cacheKey: String) -> String {
        return cacheDirectory.appendingPathComponent("\(cacheKey).mp3").path
    }

    /// Get file URL for cache key
    func fileURL(for cacheKey: String) -> URL {
        return cacheDirectory.appendingPathComponent("\(cacheKey).mp3")
    }

    // MARK: - Cache Operations

    /// Check if audio is cached
    func isCached(paragraphId: UUID, voiceId: String, speed: Float) -> Bool {
        let key = cacheKey(paragraphId: paragraphId, voiceId: voiceId, speed: speed)
        let path = filePath(for: key)
        return fileManager.fileExists(atPath: path)
    }

    /// Store audio data in cache
    func store(
        audioData: Data,
        paragraphId: UUID,
        voiceId: String,
        speed: Float,
        duration: Double
    ) throws -> AudioSegmentEntity {
        let key = cacheKey(paragraphId: paragraphId, voiceId: voiceId, speed: speed)
        let path = filePath(for: key)
        let url = URL(fileURLWithPath: path)

        // Write audio data to file
        try audioData.write(to: url)

        // Get file size
        let attributes = try fileManager.attributesOfItem(atPath: path)
        let fileSize = attributes[.size] as? Int64 ?? 0

        // Create Core Data entity
        let context = coreDataStack.viewContext
        let audioSegment = AudioSegmentEntity(
            context: context,
            paragraphId: paragraphId,
            voiceId: voiceId,
            speed: speed,
            filePath: path,
            duration: duration,
            fileSize: fileSize
        )

        // Save to Core Data
        coreDataStack.saveContext(context)

        // Cleanup if over limit
        performCleanupIfNeeded()

        return audioSegment
    }

    /// Retrieve audio data from cache
    func retrieve(paragraphId: UUID, voiceId: String, speed: Float) -> Data? {
        let key = cacheKey(paragraphId: paragraphId, voiceId: voiceId, speed: speed)
        let path = filePath(for: key)

        guard fileManager.fileExists(atPath: path) else {
            return nil
        }

        // Update last accessed time in Core Data
        updateLastAccessed(paragraphId: paragraphId, voiceId: voiceId, speed: speed)

        return try? Data(contentsOf: URL(fileURLWithPath: path))
    }

    /// Get audio segment entity from Core Data
    func getAudioSegment(paragraphId: UUID, voiceId: String, speed: Float) -> AudioSegmentEntity? {
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<AudioSegmentEntity> = AudioSegmentEntity.fetchRequest()

        fetchRequest.predicate = NSPredicate(
            format: "paragraphId == %@ AND voiceId == %@ AND speed == %f",
            paragraphId as CVarArg,
            voiceId,
            speed
        )

        return try? context.fetch(fetchRequest).first
    }

    /// Update last accessed timestamp
    private func updateLastAccessed(paragraphId: UUID, voiceId: String, speed: Float) {
        let context = coreDataStack.viewContext

        if let audioSegment = getAudioSegment(paragraphId: paragraphId, voiceId: voiceId, speed: speed) {
            audioSegment.updateLastAccessed()
            coreDataStack.saveContext(context)
        }
    }

    /// Delete specific audio from cache
    func delete(paragraphId: UUID, voiceId: String, speed: Float) throws {
        let key = cacheKey(paragraphId: paragraphId, voiceId: voiceId, speed: speed)
        let path = filePath(for: key)

        // Delete file
        if fileManager.fileExists(atPath: path) {
            try fileManager.removeItem(atPath: path)
        }

        // Delete Core Data entity
        let context = coreDataStack.viewContext
        if let audioSegment = getAudioSegment(paragraphId: paragraphId, voiceId: voiceId, speed: speed) {
            context.delete(audioSegment)
            coreDataStack.saveContext(context)
        }
    }

    // MARK: - Cache Cleanup (LRU)

    /// Get current cache size in bytes
    func getCurrentCacheSize() -> Int64 {
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<AudioSegmentEntity> = AudioSegmentEntity.fetchRequest()

        guard let segments = try? context.fetch(fetchRequest) else {
            return 0
        }

        return segments.reduce(0) { $0 + $1.fileSize }
    }

    /// Perform cleanup if cache exceeds max size
    func performCleanupIfNeeded() {
        let currentSize = getCurrentCacheSize()

        guard currentSize > maxCacheSize else {
            return
        }

        let bytesToFree = currentSize - maxCacheSize + (50 * 1024 * 1024) // Free extra 50MB
        cleanupLRU(bytesToFree: bytesToFree)
    }

    /// Cleanup least recently used segments
    private func cleanupLRU(bytesToFree: Int64) {
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<AudioSegmentEntity> = AudioSegmentEntity.fetchRequest()

        // Sort by last accessed (oldest first)
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "lastAccessedAt", ascending: true)
        ]

        guard let segments = try? context.fetch(fetchRequest) else {
            return
        }

        var freedBytes: Int64 = 0

        for segment in segments {
            guard freedBytes < bytesToFree else {
                break
            }

            // Don't delete if this is from currently playing book
            if isCurrentlyPlaying(segment: segment) {
                continue
            }

            // Delete the file
            if fileManager.fileExists(atPath: segment.filePath) {
                try? fileManager.removeItem(atPath: segment.filePath)
                freedBytes += segment.fileSize
            }

            // Delete Core Data entity
            context.delete(segment)
        }

        coreDataStack.saveContext(context)

        print("🧹 Cache cleanup: Freed \(freedBytes / 1024 / 1024)MB")
    }

    /// Check if segment belongs to currently playing book
    private func isCurrentlyPlaying(segment: AudioSegmentEntity) -> Bool {
        // TODO: Implement check against current playback state
        // For now, we'll consider segments accessed in the last 5 minutes as "currently playing"
        let fiveMinutesAgo = Date().addingTimeInterval(-5 * 60)
        return segment.lastAccessedAt > fiveMinutesAgo
    }

    /// Clear all cache
    func clearAllCache() throws {
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<AudioSegmentEntity> = AudioSegmentEntity.fetchRequest()

        guard let segments = try? context.fetch(fetchRequest) else {
            return
        }

        for segment in segments {
            // Delete file
            if fileManager.fileExists(atPath: segment.filePath) {
                try? fileManager.removeItem(atPath: segment.filePath)
            }

            // Delete entity
            context.delete(segment)
        }

        coreDataStack.saveContext(context)
    }

    /// Clear cache for specific book
    func clearCache(forBookId bookId: UUID) throws {
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<AudioSegmentEntity> = AudioSegmentEntity.fetchRequest()

        // Get all segments for paragraphs in this book
        // This requires joining through paragraph -> chapter -> book
        // For now, we'll need to implement this when we have the full paragraph relationship

        guard let segments = try? context.fetch(fetchRequest) else {
            return
        }

        for segment in segments {
            // Check if segment belongs to this book
            if segment.paragraph?.chapter?.book?.id == bookId {
                // Delete file
                if fileManager.fileExists(atPath: segment.filePath) {
                    try? fileManager.removeItem(atPath: segment.filePath)
                }

                // Delete entity
                context.delete(segment)
            }
        }

        coreDataStack.saveContext(context)
    }

    // MARK: - Configuration

    /// Set maximum cache size
    func setMaxCacheSize(megabytes: Int) {
        maxCacheSize = Int64(megabytes) * 1024 * 1024
        performCleanupIfNeeded()
    }

    /// Get maximum cache size in MB
    func getMaxCacheSizeMB() -> Int {
        return Int(maxCacheSize / 1024 / 1024)
    }

    // MARK: - Statistics

    /// Get cache statistics
    func getCacheStatistics() -> CacheStatistics {
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<AudioSegmentEntity> = AudioSegmentEntity.fetchRequest()

        guard let segments = try? context.fetch(fetchRequest) else {
            return CacheStatistics(
                totalSize: 0,
                segmentCount: 0,
                maxSize: maxCacheSize,
                utilizationPercentage: 0
            )
        }

        let totalSize = segments.reduce(0) { $0 + $1.fileSize }
        let utilizationPercentage = Double(totalSize) / Double(maxCacheSize) * 100

        return CacheStatistics(
            totalSize: totalSize,
            segmentCount: segments.count,
            maxSize: maxCacheSize,
            utilizationPercentage: utilizationPercentage
        )
    }
}

// MARK: - Cache Statistics

struct CacheStatistics {
    let totalSize: Int64
    let segmentCount: Int
    let maxSize: Int64
    let utilizationPercentage: Double

    var totalSizeMB: Double {
        return Double(totalSize) / 1024 / 1024
    }

    var maxSizeMB: Double {
        return Double(maxSize) / 1024 / 1024
    }
}
