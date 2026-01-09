import Foundation
import AVFoundation

// MARK: - Playback State

/// Current state of the audio player
enum PlaybackState: Equatable {
    case stopped
    case buffering
    case playing
    case paused
    case error(String)

    var isPlaying: Bool {
        if case .playing = self {
            return true
        }
        return false
    }

    var displayText: String {
        switch self {
        case .stopped:
            return "Stopped"
        case .buffering:
            return "Loading..."
        case .playing:
            return "Playing"
        case .paused:
            return "Paused"
        case .error(let message):
            return "Error: \(message)"
        }
    }
}

// MARK: - Queue Item

/// Represents a paragraph in the audio queue
struct AudioQueueItem: Identifiable, Equatable {
    let id: UUID
    let paragraphId: UUID
    let chapterId: UUID
    let bookId: UUID
    let text: String
    let chapterTitle: String
    let order: Int
    let voice: TTSVoice
    let speed: TTSSpeed

    /// Audio data (may be nil if not yet loaded)
    var audioData: Data?

    /// File URL if cached
    var cachedFileURL: URL?

    /// Duration in seconds (estimated or actual)
    var duration: TimeInterval

    /// Whether audio is ready to play
    var isReady: Bool {
        audioData != nil || cachedFileURL != nil
    }

    /// Cache key for this item
    var cacheKey: String {
        "\(paragraphId.uuidString)_\(voice.rawValue)_\(speed.value)"
    }

    static func == (lhs: AudioQueueItem, rhs: AudioQueueItem) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Playback Progress

/// Progress information for current playback
struct PlaybackProgress: Equatable {
    let currentTime: TimeInterval
    let duration: TimeInterval
    let paragraphId: UUID
    let chapterId: UUID
    let bookId: UUID

    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }

    var remainingTime: TimeInterval {
        duration - currentTime
    }

    var formattedCurrentTime: String {
        formatTime(currentTime)
    }

    var formattedDuration: String {
        formatTime(duration)
    }

    var formattedRemainingTime: String {
        formatTime(remainingTime)
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) / 60 % 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}

// MARK: - Audio Session Configuration

/// Configuration for AVAudioSession
struct AudioSessionConfig {
    let category: AVAudioSession.Category
    let mode: AVAudioSession.Mode
    let options: AVAudioSession.CategoryOptions

    static let `default` = AudioSessionConfig(
        category: .playback,
        mode: .spokenAudio,
        options: [.allowBluetooth, .allowBluetoothA2DP, .allowAirPlay]
    )
}

// MARK: - Queue Manager Configuration

/// Configuration for AudioQueueManager
struct AudioQueueConfig {
    /// Number of paragraphs to pre-fetch ahead
    let prefetchCount: Int

    /// Maximum size of the queue buffer
    let maxQueueSize: Int

    /// Whether to enable gapless playback
    let enableGaplessPlayback: Bool

    /// Fade duration between tracks (seconds)
    let fadeDuration: TimeInterval

    static let `default` = AudioQueueConfig(
        prefetchCount: 3,
        maxQueueSize: 10,
        enableGaplessPlayback: true,
        fadeDuration: 0.0
    )
}

// MARK: - Audio Error

/// Errors that can occur during audio playback
enum AudioError: LocalizedError {
    case audioDataNotAvailable
    case failedToLoadAudio(Error)
    case audioSessionSetupFailed(Error)
    case playerCreationFailed(Error)
    case queueEmpty
    case invalidSeekPosition
    case bufferingTimeout

    var errorDescription: String? {
        switch self {
        case .audioDataNotAvailable:
            return "Audio data is not available"
        case .failedToLoadAudio(let error):
            return "Failed to load audio: \(error.localizedDescription)"
        case .audioSessionSetupFailed(let error):
            return "Failed to setup audio session: \(error.localizedDescription)"
        case .playerCreationFailed(let error):
            return "Failed to create audio player: \(error.localizedDescription)"
        case .queueEmpty:
            return "Audio queue is empty"
        case .invalidSeekPosition:
            return "Invalid seek position"
        case .bufferingTimeout:
            return "Buffering timed out"
        }
    }
}

// MARK: - Playback Options

/// Options for starting playback
struct PlaybackOptions {
    /// Voice to use for TTS
    let voice: TTSVoice

    /// Playback speed
    let speed: TTSSpeed

    /// Whether to start from beginning or resume
    let resumeFromSaved: Bool

    static let `default` = PlaybackOptions(
        voice: .default,
        speed: .normal,
        resumeFromSaved: true
    )
}

// MARK: - Chapter Progress

/// Progress information for a chapter
struct ChapterProgress: Equatable {
    let chapterId: UUID
    let chapterTitle: String
    let currentParagraphIndex: Int
    let totalParagraphs: Int
    let elapsedTime: TimeInterval
    let totalDuration: TimeInterval

    var progress: Double {
        guard totalParagraphs > 0 else { return 0 }
        return Double(currentParagraphIndex) / Double(totalParagraphs)
    }

    var remainingParagraphs: Int {
        totalParagraphs - currentParagraphIndex
    }
}
