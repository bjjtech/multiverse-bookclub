import Foundation

/// Service for generating text-to-speech audio using OpenAI API
@MainActor
class TTSService: ObservableObject {

    // MARK: - Properties

    @Published var isGenerating = false
    @Published var lastError: TTSError?

    private let apiEndpoint = "https://api.openai.com/v1/audio/speech"
    private let keychainManager = KeychainManager.shared
    private var configuration: TTSConfiguration?

    // MARK: - Initialization

    static let shared = TTSService()

    private init() {
        // Try to load API key on init
        if let apiKey = try? keychainManager.getOpenAIAPIKey() {
            self.configuration = TTSConfiguration(apiKey: apiKey)
        }
    }

    // MARK: - Configuration

    /// Configure the service with an API key
    func configure(apiKey: String) throws {
        guard keychainManager.validateOpenAIAPIKey(apiKey) else {
            throw TTSError.invalidAPIKey
        }

        try keychainManager.setOpenAIAPIKey(apiKey)
        self.configuration = TTSConfiguration(apiKey: apiKey)
    }

    /// Check if service is configured with API key
    func isConfigured() -> Bool {
        configuration != nil
    }

    /// Get current configuration
    func getConfiguration() -> TTSConfiguration? {
        configuration
    }

    /// Reset configuration (for testing)
    func resetConfiguration() {
        self.configuration = nil
    }

    // MARK: - TTS Generation

    /// Generate speech audio from text
    /// - Parameters:
    ///   - text: The text to convert to speech
    ///   - voice: The voice to use (default: nova)
    ///   - speed: Playback speed (default: 1.0x)
    ///   - model: TTS model to use (default: tts-1)
    /// - Returns: TTSResponse containing audio data
    func generateSpeech(
        text: String,
        voice: TTSVoice = .default,
        speed: TTSSpeed = .normal,
        model: TTSModel = .default
    ) async throws -> TTSResponse {

        guard let config = configuration else {
            throw TTSError.invalidAPIKey
        }

        // Validate input
        try validateInput(text)

        isGenerating = true
        lastError = nil

        defer {
            isGenerating = false
        }

        // Create request
        let request = TTSRequest(
            text: text,
            voice: voice,
            speed: speed,
            model: model,
            format: .mp3
        )

        // Attempt generation with retry logic
        var lastError: Error?
        for attempt in 0..<config.maxRetries {
            do {
                let response = try await performRequest(request, config: config)
                return response
            } catch let error as TTSError {
                lastError = error

                // Don't retry on certain errors
                switch error {
                case .invalidAPIKey, .invalidInput, .quotaExceeded:
                    throw error
                case .rateLimitExceeded:
                    // Wait before retrying
                    if attempt < config.maxRetries - 1 {
                        try await Task.sleep(for: .seconds(2 * (attempt + 1)))
                        continue
                    }
                    throw error
                default:
                    // Retry network and timeout errors
                    if attempt < config.maxRetries - 1 {
                        try await Task.sleep(for: .milliseconds(500 * (attempt + 1)))
                        continue
                    }
                }
            } catch {
                lastError = error
                if attempt < config.maxRetries - 1 {
                    try await Task.sleep(for: .milliseconds(500 * (attempt + 1)))
                    continue
                }
            }
        }

        // All retries failed
        throw TTSError.unknown(lastError ?? NSError(domain: "TTSService", code: -1))
    }

    // MARK: - Private Methods

    private func performRequest(_ request: TTSRequest, config: TTSConfiguration) async throws -> TTSResponse {

        // Create URL request
        guard let url = URL(string: apiEndpoint) else {
            throw TTSError.invalidInput("Invalid API endpoint")
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.timeoutInterval = config.timeoutSeconds
        urlRequest.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Encode request body
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        urlRequest.httpBody = try encoder.encode(request)

        // Perform request
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        // Check HTTP response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw TTSError.networkError(NSError(domain: "TTSService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response"]))
        }

        // Handle errors
        try handleHTTPResponse(httpResponse, data: data)

        // Create response
        let ttsResponse = TTSResponse(
            audioData: data,
            format: .mp3,
            requestText: request.input,
            voice: TTSVoice(rawValue: request.voice) ?? .default,
            speed: TTSSpeed(request.speed ?? 1.0),
            generatedAt: Date()
        )

        return ttsResponse
    }

    private func handleHTTPResponse(_ response: HTTPURLResponse, data: Data) throws {
        switch response.statusCode {
        case 200...299:
            // Success
            return

        case 400:
            let errorMessage = parseErrorMessage(from: data) ?? "Bad request"
            throw TTSError.invalidInput(errorMessage)

        case 401:
            throw TTSError.invalidAPIKey

        case 429:
            throw TTSError.rateLimitExceeded

        case 402, 403:
            throw TTSError.quotaExceeded

        case 408:
            throw TTSError.timeout

        case 500...599:
            let errorMessage = parseErrorMessage(from: data) ?? "Server error"
            throw TTSError.apiError(statusCode: response.statusCode, message: errorMessage)

        default:
            let errorMessage = parseErrorMessage(from: data) ?? "Unknown error"
            throw TTSError.apiError(statusCode: response.statusCode, message: errorMessage)
        }
    }

    private func parseErrorMessage(from data: Data) -> String? {
        struct ErrorResponse: Codable {
            struct ErrorDetail: Codable {
                let message: String
            }
            let error: ErrorDetail
        }

        guard let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) else {
            return nil
        }

        return errorResponse.error.message
    }

    private func validateInput(_ text: String) throws {
        // Remove whitespace for validation
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Check if empty
        guard !trimmed.isEmpty else {
            throw TTSError.invalidInput("Text cannot be empty")
        }

        // Check length (OpenAI has a 4096 character limit)
        guard trimmed.count <= 4096 else {
            throw TTSError.invalidInput("Text exceeds 4096 character limit")
        }
    }

    // MARK: - Utility Methods

    /// Estimate cost for TTS generation (in USD)
    /// Based on OpenAI pricing: $15 per 1M characters for tts-1, $30 for tts-1-hd
    func estimateCost(text: String, model: TTSModel = .default) -> Double {
        let characterCount = text.count
        let costPerMillionChars: Double = model == .tts1 ? 15.0 : 30.0
        return (Double(characterCount) / 1_000_000.0) * costPerMillionChars
    }

    /// Estimate duration of generated audio (in seconds)
    func estimateDuration(text: String, speed: TTSSpeed = .normal) -> Double {
        let words = text.split(separator: " ").count
        let baseSeconds = (Double(words) / 150.0) * 60.0 // ~150 words per minute
        return baseSeconds / speed.value
    }

    /// Calculate character count for cost estimation
    func characterCount(_ text: String) -> Int {
        text.count
    }
}

// MARK: - Batch Generation

extension TTSService {

    /// Generate speech for multiple text segments
    func generateBatch(
        segments: [String],
        voice: TTSVoice = .default,
        speed: TTSSpeed = .normal,
        model: TTSModel = .default,
        progressHandler: ((Int, Int) -> Void)? = nil
    ) async throws -> [TTSResponse] {

        var responses: [TTSResponse] = []

        for (index, segment) in segments.enumerated() {
            let response = try await generateSpeech(
                text: segment,
                voice: voice,
                speed: speed,
                model: model
            )
            responses.append(response)

            // Report progress
            progressHandler?(index + 1, segments.count)
        }

        return responses
    }
}

// MARK: - Voice Preview

extension TTSService {

    /// Generate a short preview for a voice
    func generateVoicePreview(
        voice: TTSVoice,
        speed: TTSSpeed = .normal
    ) async throws -> TTSResponse {
        let previewText = "Hello! This is a preview of the \(voice.displayName) voice."

        return try await generateSpeech(
            text: previewText,
            voice: voice,
            speed: speed,
            model: .tts1 // Use fast model for previews
        )
    }
}
