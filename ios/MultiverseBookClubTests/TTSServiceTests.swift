import XCTest
@testable import MultiverseBookClub

/// Unit tests for TTS service
@MainActor
final class TTSServiceTests: XCTestCase {

    var ttsService: TTSService!
    var keychainManager: KeychainManager!

    override func setUp() async throws {
        try await super.setUp()
        ttsService = TTSService.shared
        keychainManager = KeychainManager.shared

        // Clean up any existing API key and reset configuration
        try? keychainManager.deleteOpenAIAPIKey()
        ttsService.resetConfiguration()
    }

    override func tearDown() async throws {
        // Clean up
        try? keychainManager.deleteOpenAIAPIKey()
        try await super.tearDown()
    }

    // MARK: - Configuration Tests

    func testConfigureWithValidAPIKey() throws {
        // Given
        let validKey = "sk-proj-test1234567890abcdefghijklmnop"

        // When
        try ttsService.configure(apiKey: validKey)

        // Then
        XCTAssertTrue(ttsService.isConfigured())
        XCTAssertNotNil(ttsService.getConfiguration())
        XCTAssertEqual(ttsService.getConfiguration()?.apiKey, validKey)
    }

    func testConfigureWithInvalidAPIKey() {
        // Given
        let invalidKey = "invalid-key"

        // When/Then
        XCTAssertThrowsError(try ttsService.configure(apiKey: invalidKey)) { error in
            guard let ttsError = error as? TTSError else {
                XCTFail("Expected TTSError")
                return
            }

            if case .invalidAPIKey = ttsError {
                // Expected error
            } else {
                XCTFail("Expected invalidAPIKey error")
            }
        }
    }

    func testIsConfiguredReturnsFalseWhenNotConfigured() {
        // Given/When/Then
        XCTAssertFalse(ttsService.isConfigured())
    }

    // MARK: - Input Validation Tests

    func testValidateEmptyInput() async throws {
        // Given
        let validKey = "sk-proj-test1234567890abcdefghijklmnop"
        try ttsService.configure(apiKey: validKey)

        // When/Then
        do {
            _ = try await ttsService.generateSpeech(text: "")
            XCTFail("Should throw error for empty text")
        } catch let error as TTSError {
            if case .invalidInput(let message) = error {
                XCTAssertTrue(message.contains("empty"))
            } else {
                XCTFail("Expected invalidInput error")
            }
        }
    }

    func testValidateWhitespaceOnlyInput() async throws {
        // Given
        let validKey = "sk-proj-test1234567890abcdefghijklmnop"
        try ttsService.configure(apiKey: validKey)

        // When/Then
        do {
            _ = try await ttsService.generateSpeech(text: "   \n\t   ")
            XCTFail("Should throw error for whitespace-only text")
        } catch let error as TTSError {
            if case .invalidInput(let message) = error {
                XCTAssertTrue(message.contains("empty"))
            } else {
                XCTFail("Expected invalidInput error")
            }
        }
    }

    func testValidateTooLongInput() async throws {
        // Given
        let validKey = "sk-proj-test1234567890abcdefghijklmnop"
        try ttsService.configure(apiKey: validKey)
        let longText = String(repeating: "a", count: 4097)

        // When/Then
        do {
            _ = try await ttsService.generateSpeech(text: longText)
            XCTFail("Should throw error for text exceeding 4096 characters")
        } catch let error as TTSError {
            if case .invalidInput(let message) = error {
                XCTAssertTrue(message.contains("4096"))
            } else {
                XCTFail("Expected invalidInput error")
            }
        }
    }

    func testGenerateSpeechRequiresConfiguration() async {
        // Given - no configuration

        // When/Then
        do {
            _ = try await ttsService.generateSpeech(text: "Hello world")
            XCTFail("Should throw error when not configured")
        } catch let error as TTSError {
            if case .invalidAPIKey = error {
                // Expected
            } else {
                XCTFail("Expected invalidAPIKey error")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    // MARK: - Cost Estimation Tests

    func testEstimateCostForStandardModel() {
        // Given
        let text = String(repeating: "a", count: 1000) // 1000 characters

        // When
        let cost = ttsService.estimateCost(text: text, model: .tts1)

        // Then
        // $15 per 1M characters = $0.000015 per character
        // 1000 chars = $0.015
        XCTAssertEqual(cost, 0.015, accuracy: 0.0001)
    }

    func testEstimateCostForHDModel() {
        // Given
        let text = String(repeating: "a", count: 1000) // 1000 characters

        // When
        let cost = ttsService.estimateCost(text: text, model: .tts1HD)

        // Then
        // $30 per 1M characters = $0.00003 per character
        // 1000 chars = $0.030
        XCTAssertEqual(cost, 0.030, accuracy: 0.0001)
    }

    func testEstimateCostForLargeText() {
        // Given
        let text = String(repeating: "a", count: 100_000) // 100k characters

        // When
        let cost = ttsService.estimateCost(text: text, model: .tts1)

        // Then
        XCTAssertEqual(cost, 1.5, accuracy: 0.01)
    }

    // MARK: - Duration Estimation Tests

    func testEstimateDurationNormalSpeed() {
        // Given
        // 150 words = 1 minute at 1x speed
        let text = String(repeating: "word ", count: 150)

        // When
        let duration = ttsService.estimateDuration(text: text, speed: .normal)

        // Then
        XCTAssertEqual(duration, 60.0, accuracy: 1.0)
    }

    func testEstimateDurationFastSpeed() {
        // Given
        let text = String(repeating: "word ", count: 150) // 150 words

        // When
        let duration = ttsService.estimateDuration(text: text, speed: .fast)

        // Then
        // At 1.25x speed, should be 60 / 1.25 = 48 seconds
        XCTAssertEqual(duration, 48.0, accuracy: 1.0)
    }

    func testEstimateDurationSlowSpeed() {
        // Given
        let text = String(repeating: "word ", count: 150) // 150 words

        // When
        let duration = ttsService.estimateDuration(text: text, speed: .slow)

        // Then
        // At 0.75x speed, should be 60 / 0.75 = 80 seconds
        XCTAssertEqual(duration, 80.0, accuracy: 1.0)
    }

    // MARK: - Character Count Tests

    func testCharacterCount() {
        // Given
        let text = "Hello, world!"

        // When
        let count = ttsService.characterCount(text)

        // Then
        XCTAssertEqual(count, 13)
    }

    func testCharacterCountEmptyString() {
        // Given
        let text = ""

        // When
        let count = ttsService.characterCount(text)

        // Then
        XCTAssertEqual(count, 0)
    }

    // MARK: - Model Tests

    func testTTSVoiceDefault() {
        XCTAssertEqual(TTSVoice.default, .nova)
    }

    func testTTSVoiceDisplayNames() {
        XCTAssertEqual(TTSVoice.alloy.displayName, "Alloy")
        XCTAssertEqual(TTSVoice.echo.displayName, "Echo")
        XCTAssertEqual(TTSVoice.fable.displayName, "Fable")
        XCTAssertEqual(TTSVoice.onyx.displayName, "Onyx")
        XCTAssertEqual(TTSVoice.nova.displayName, "Nova")
        XCTAssertEqual(TTSVoice.shimmer.displayName, "Shimmer")
    }

    func testTTSSpeedClamping() {
        // Test lower bound
        let tooSlow = TTSSpeed(-1.0)
        XCTAssertEqual(tooSlow.value, 0.25)

        // Test upper bound
        let tooFast = TTSSpeed(10.0)
        XCTAssertEqual(tooFast.value, 4.0)

        // Test normal range
        let normal = TTSSpeed(1.5)
        XCTAssertEqual(normal.value, 1.5)
    }

    func testTTSSpeedDisplayText() {
        let speed = TTSSpeed(1.25)
        XCTAssertEqual(speed.displayText, "1.2x")
    }

    func testTTSSpeedPresets() {
        XCTAssertEqual(TTSSpeed.presets.count, 9)
        XCTAssertTrue(TTSSpeed.presets.contains(where: { $0.value == 1.0 }))
    }

    func testTTSModelDefault() {
        XCTAssertEqual(TTSModel.default, .tts1)
    }

    func testTTSModelDisplayNames() {
        XCTAssertEqual(TTSModel.tts1.displayName, "Standard (Fast)")
        XCTAssertEqual(TTSModel.tts1HD.displayName, "HD (High Quality)")
    }

    func testTTSAudioFormatDefault() {
        XCTAssertEqual(TTSAudioFormat.default, .mp3)
    }

    func testTTSAudioFormatMimeTypes() {
        XCTAssertEqual(TTSAudioFormat.mp3.mimeType, "audio/mpeg")
        XCTAssertEqual(TTSAudioFormat.opus.mimeType, "audio/opus")
        XCTAssertEqual(TTSAudioFormat.aac.mimeType, "audio/aac")
        XCTAssertEqual(TTSAudioFormat.flac.mimeType, "audio/flac")
    }

    // MARK: - Configuration Model Tests

    func testTTSConfigurationDefaults() {
        // Given
        let config = TTSConfiguration(apiKey: "sk-test")

        // Then
        XCTAssertEqual(config.apiKey, "sk-test")
        XCTAssertEqual(config.model, .tts1)
        XCTAssertEqual(config.defaultVoice, .nova)
        XCTAssertEqual(config.defaultSpeed.value, 1.0)
        XCTAssertEqual(config.maxRetries, 3)
        XCTAssertEqual(config.timeoutSeconds, 30)
    }

    func testTTSConfigurationCustomValues() {
        // Given
        let config = TTSConfiguration(
            apiKey: "sk-test",
            model: .tts1HD,
            defaultVoice: .alloy,
            defaultSpeed: TTSSpeed(1.5),
            maxRetries: 5,
            timeoutSeconds: 60
        )

        // Then
        XCTAssertEqual(config.model, .tts1HD)
        XCTAssertEqual(config.defaultVoice, .alloy)
        XCTAssertEqual(config.defaultSpeed.value, 1.5)
        XCTAssertEqual(config.maxRetries, 5)
        XCTAssertEqual(config.timeoutSeconds, 60)
    }

    // MARK: - Error Description Tests

    func testTTSErrorDescriptions() {
        XCTAssertNotNil(TTSError.invalidAPIKey.errorDescription)
        XCTAssertNotNil(TTSError.invalidInput("test").errorDescription)
        XCTAssertNotNil(TTSError.networkError(NSError(domain: "test", code: 1)).errorDescription)
        XCTAssertNotNil(TTSError.apiError(statusCode: 500, message: "test").errorDescription)
        XCTAssertNotNil(TTSError.rateLimitExceeded.errorDescription)
        XCTAssertNotNil(TTSError.quotaExceeded.errorDescription)
        XCTAssertNotNil(TTSError.timeout.errorDescription)
        XCTAssertNotNil(TTSError.unknown(NSError(domain: "test", code: 1)).errorDescription)
    }

    // MARK: - Request Model Tests

    func testTTSRequestCreation() {
        // Given
        let request = TTSRequest(
            text: "Hello, world!",
            voice: .nova,
            speed: TTSSpeed(1.25),
            model: .tts1,
            format: .mp3
        )

        // Then
        XCTAssertEqual(request.input, "Hello, world!")
        XCTAssertEqual(request.voice, "nova")
        XCTAssertEqual(request.speed, 1.25)
        XCTAssertEqual(request.model, "tts-1")
        XCTAssertEqual(request.responseFormat, "mp3")
    }

    func testTTSRequestDefaultValues() {
        // Given
        let request = TTSRequest(text: "Test")

        // Then
        XCTAssertEqual(request.voice, "nova")
        XCTAssertEqual(request.speed, 1.0)
        XCTAssertEqual(request.model, "tts-1")
        XCTAssertEqual(request.responseFormat, "mp3")
    }

    // MARK: - Response Model Tests

    func testTTSResponseFileSizeCalculation() {
        // Given
        let data = Data(repeating: 0, count: 2048) // 2KB
        let response = TTSResponse(
            audioData: data,
            format: .mp3,
            requestText: "Test",
            voice: .nova,
            speed: .normal,
            generatedAt: Date()
        )

        // Then
        XCTAssertEqual(response.fileSizeKB, 2)
    }

    func testTTSResponseDurationEstimation() {
        // Given
        let text = String(repeating: "word ", count: 150) // 150 words
        let response = TTSResponse(
            audioData: Data(),
            format: .mp3,
            requestText: text,
            voice: .nova,
            speed: .normal,
            generatedAt: Date()
        )

        // Then
        // 150 words at ~150 words/min = ~60 seconds
        XCTAssertEqual(response.estimatedDurationSeconds, 60.0, accuracy: 1.0)
    }
}
