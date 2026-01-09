import Foundation
import CoreData

@objc(AudioSegmentEntity)
public class AudioSegmentEntity: NSManagedObject {

    /// Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        id: UUID = UUID(),
        paragraphId: UUID,
        voiceId: String,
        speed: Float,
        filePath: String,
        duration: Double,
        fileSize: Int64
    ) {
        self.init(context: context)
        self.id = id
        self.paragraphId = paragraphId
        self.voiceId = voiceId
        self.speed = speed
        self.filePath = filePath
        self.duration = duration
        self.fileSize = fileSize
        self.generatedAt = Date()
        self.lastAccessedAt = Date()
    }

    /// Generates a cache key for this audio segment
    var cacheKey: String {
        return "\(paragraphId.uuidString)_\(voiceId)_\(String(format: "%.1f", speed))"
    }

    /// Update the last accessed timestamp
    func updateLastAccessed() {
        lastAccessedAt = Date()
    }

    /// Check if the audio file exists on disk
    func audioFileExists() -> Bool {
        let fileManager = FileManager.default
        return fileManager.fileExists(atPath: filePath)
    }

    /// Delete the audio file from disk
    func deleteAudioFile() throws {
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: filePath) {
            try fileManager.removeItem(atPath: filePath)
        }
    }

    /// File URL for the audio segment
    var fileURL: URL {
        return URL(fileURLWithPath: filePath)
    }
}
