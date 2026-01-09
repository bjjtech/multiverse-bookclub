import Foundation

// MARK: - TTS Voice

/// Available OpenAI TTS voices
enum TTSVoice: String, CaseIterable, Codable {
    case alloy
    case echo
    case fable
    case onyx
    case nova
    case shimmer

    var displayName: String {
        rawValue.capitalized
    }

    var description: String {
        switch self {
        case .alloy:
            return "Neutral and balanced"
        case .echo:
            return "Male, clear and articulate"
        case .fable:
            return "British accent, expressive"
        case .onyx:
            return "Deep male voice"
        case .nova:
            return "Female, warm and engaging"
        case .shimmer:
            return "Female, bright and energetic"
        }
    }

    /// Default voice per OPENSPEC
    static let `default` = TTSVoice.nova
}

// MARK: - TTS Speed

/// Playback speed multiplier (0.5x - 3.0x)
struct TTSSpeed: Codable, Equatable {
    let value: Double

    init(_ value: Double) {
        // Clamp to OpenAI's supported range
        self.value = min(max(value, 0.25), 4.0)
    }

    var displayText: String {
        String(format: "%.1fx", value)
    }

    // Preset speeds
    static let normal = TTSSpeed(1.0)
    static let slow = TTSSpeed(0.75)
    static let fast = TTSSpeed(1.25)
    static let veryFast = TTSSpeed(1.5)

    static let presets: [TTSSpeed] = [
        TTSSpeed(0.5),
        TTSSpeed(0.75),
        TTSSpeed(1.0),
        TTSSpeed(1.25),
        TTSSpeed(1.5),
        TTSSpeed(1.75),
        TTSSpeed(2.0),
        TTSSpeed(2.5),
        TTSSpeed(3.0)
    ]
}

// MARK: - TTS Model

/// OpenAI TTS model selection
enum TTSModel: String, Codable {
    case tts1 = "tts-1"           // Optimized for speed
    case tts1HD = "tts-1-hd"      // Optimized for quality

    var displayName: String {
        switch self {
        case .tts1:
            return "Standard (Fast)"
        case .tts1HD:
            return "HD (High Quality)"
        }
    }

    /// Default model per OPENSPEC (use fast for realtime)
    static let `default` = TTSModel.tts1
}

// MARK: - TTS Request

/// Request parameters for OpenAI TTS API
struct TTSRequest: Codable {
    let model: String
    let input: String
    let voice: String
    let speed: Double?
    let responseFormat: String?

    enum CodingKeys: String, CodingKey {
        case model
        case input
        case voice
        case speed
        case responseFormat = "response_format"
    }

    init(
        text: String,
        voice: TTSVoice = .default,
        speed: TTSSpeed = .normal,
        model: TTSModel = .default,
        format: TTSAudioFormat = .mp3
    ) {
        self.model = model.rawValue
        self.input = text
        self.voice = voice.rawValue
        self.speed = speed.value
        self.responseFormat = format.rawValue
    }
}

// MARK: - Audio Format

/// Audio format for TTS output
enum TTSAudioFormat: String, Codable {
    case mp3
    case opus
    case aac
    case flac

    var fileExtension: String {
        rawValue
    }

    var mimeType: String {
        switch self {
        case .mp3:
            return "audio/mpeg"
        case .opus:
            return "audio/opus"
        case .aac:
            return "audio/aac"
        case .flac:
            return "audio/flac"
        }
    }

    /// Default format (MP3 for compatibility)
    static let `default` = TTSAudioFormat.mp3
}

// MARK: - TTS Response

/// Response from TTS generation
struct TTSResponse {
    let audioData: Data
    let format: TTSAudioFormat
    let requestText: String
    let voice: TTSVoice
    let speed: TTSSpeed
    let generatedAt: Date

    var fileSizeKB: Int {
        audioData.count / 1024
    }

    var estimatedDurationSeconds: Double {
        // Rough estimate: ~150 words per minute at 1x speed
        let words = requestText.split(separator: " ").count
        let baseSeconds = (Double(words) / 150.0) * 60.0
        return baseSeconds / speed.value
    }
}

// MARK: - TTS Configuration

/// Configuration for TTS service
struct TTSConfiguration {
    let apiKey: String
    let model: TTSModel
    let defaultVoice: TTSVoice
    let defaultSpeed: TTSSpeed
    let maxRetries: Int
    let timeoutSeconds: TimeInterval

    init(
        apiKey: String,
        model: TTSModel = .default,
        defaultVoice: TTSVoice = .default,
        defaultSpeed: TTSSpeed = .normal,
        maxRetries: Int = 3,
        timeoutSeconds: TimeInterval = 30
    ) {
        self.apiKey = apiKey
        self.model = model
        self.defaultVoice = defaultVoice
        self.defaultSpeed = defaultSpeed
        self.maxRetries = maxRetries
        self.timeoutSeconds = timeoutSeconds
    }
}

// MARK: - TTS Error

/// Errors that can occur during TTS generation
enum TTSError: LocalizedError {
    case invalidAPIKey
    case invalidInput(String)
    case networkError(Error)
    case apiError(statusCode: Int, message: String)
    case decodingError(Error)
    case rateLimitExceeded
    case quotaExceeded
    case timeout
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "Invalid or missing OpenAI API key"
        case .invalidInput(let reason):
            return "Invalid input: \(reason)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .apiError(let statusCode, let message):
            return "API error (\(statusCode)): \(message)"
        case .decodingError(let error):
            return "Failed to process response: \(error.localizedDescription)"
        case .rateLimitExceeded:
            return "Rate limit exceeded. Please wait a moment and try again."
        case .quotaExceeded:
            return "API quota exceeded. Check your OpenAI account."
        case .timeout:
            return "Request timed out. Please try again."
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
}
