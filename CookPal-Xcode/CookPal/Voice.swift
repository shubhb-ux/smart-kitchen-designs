import AVFoundation
import Foundation
import Security
import Speech
import SwiftUI

enum VoiceProvider: String, CaseIterable, Identifiable {
    case apple = "Apple Speech"
    case eleven = "ElevenLabs"
    var id: String { rawValue }
}

enum VoiceCommand: String {
    case home, recipes, groceries, shopping, appliances, oven, routine, help
    case back, nextStep, previousStep, readStep, timer

    static func match(_ phrase: String) -> Self? {
        let words = phrase.lowercased()
            .replacingOccurrences(of: #"[^a-z ]"#, with: " ", options: .regularExpression)
            .split(separator: " ").joined(separator: " ")
        let rules: [(String, Self)] = [
            (#"^(back|go back|go to previous screen)$"#, .back),
            (#"\b(previous step|step back|last step)\b"#, .previousStep),
            (#"(^next$|\b(next step|continue cooking|move on)\b)"#, .nextStep),
            (#"\b(read (this |the )?step|hear (this |the )?step)\b"#, .readStep),
            (#"\b(start (the )?(five minute )?timer|cooking timer)\b"#, .timer),
            (#"\b(buy groceries|shopping list|uber eats)\b"#, .shopping),
            (#"\b(grocery|groceries|pantry|fridge|inventory)\b"#, .groceries),
            (#"\boven\b"#, .oven), (#"\bappliances\b"#, .appliances),
            (#"\b(routine|routines|laundry|tasks)\b"#, .routine),
            (#"\b(help|invite others|cook together)\b"#, .help),
            (#"\b(recipe|recipes)\b"#, .recipes), (#"\bhome\b"#, .home)
        ]
        return rules.first { words.range(of: $0.0, options: .regularExpression) != nil }?.1
    }
}

enum VoiceKey {
    private static var item: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: "com.shubhbutani.cookpal.voice",
         kSecAttrAccount as String: "elevenlabs"]
    }

    static func read() -> String? {
        var query = item
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var output: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &output) == errSecSuccess,
              let data = output as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func save(_ key: String) -> Bool {
        let data = Data(key.utf8)
        let changes = [kSecValueData as String: data]
        let status = SecItemUpdate(item as CFDictionary, changes as CFDictionary)
        if status == errSecSuccess { return true }
        guard status == errSecItemNotFound else { return false }
        var newItem = item
        newItem[kSecValueData as String] = data
        newItem[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(newItem as CFDictionary, nil) == errSecSuccess
    }

    static func remove() {
        SecItemDelete(item as CFDictionary)
    }
}

struct ElevenLabsSpeech {
    struct Recognition: Decodable { let text: String }
    enum Failure: LocalizedError {
        case key, usage, response
        var errorDescription: String? {
            switch self {
            case .key: "ElevenLabs rejected the key. Check that it has Speech to Text access."
            case .usage: "ElevenLabs has reached a usage limit. Try again or select Apple Speech."
            case .response: "ElevenLabs couldn’t recognise the recording. Try again."
            }
        }
    }

    static func transcription(audio: Data, key: String) async throws -> String {
        var request = URLRequest(url: URL(string: "https://api.elevenlabs.io/v1/speech-to-text")!)
        request.httpMethod = "POST"
        request.timeoutInterval = 22
        request.setValue(key, forHTTPHeaderField: "xi-api-key")
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        var body = Data("--\(boundary)\r\nContent-Disposition: form-data; name=\"model_id\"\r\n\r\nscribe_v2\r\n--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"command.m4a\"\r\nContent-Type: audio/mp4\r\n\r\n".utf8)
        body.append(audio)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        request.httpBody = body
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        switch (response as? HTTPURLResponse)?.statusCode {
        case 200: return try JSONDecoder().decode(Recognition.self, from: data).text
        case 401, 403: throw Failure.key
        case 429: throw Failure.usage
        default: throw Failure.response
        }
    }
}

@MainActor
final class VoiceSession: ObservableObject {
    enum Phase: Equatable { case idle, requesting, listening, processing }
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var message = ""
    @Published private(set) var heard = ""
    @Published private(set) var detectedSpeech = false
    @Published var provider = VoiceProvider(rawValue: UserDefaults.standard.string(forKey: "voiceProvider") ?? "") ?? .apple {
        didSet { UserDefaults.standard.set(provider.rawValue, forKey: "voiceProvider") }
    }

    private var recorder: AVAudioRecorder?
    private var audioActive = false
    private var recordingURL: URL?
    private var meter: Task<Void, Never>?
    private var timeout: Task<Void, Never>?
    private var processing: Task<Void, Never>?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognition: SFSpeechRecognitionTask?
    private var activeProvider: VoiceProvider?
    private var run = UUID()
    private var recognitionRun = UUID()
    private let narrator = AVSpeechSynthesizer()
    private var narratingRecipeStep = false
    var hasKey: Bool { VoiceKey.read() != nil }

    func start(onCommand: @escaping (VoiceCommand) -> Void) {
        guard phase == .idle else { return }
        let selected = provider
        guard selected != .eleven || hasKey else {
            message = "Add your ElevenLabs key in Voice settings, or choose Apple Speech."
            return
        }
        narrator.stopSpeaking(at: .immediate)
        phase = .requesting
        heard = ""
        detectedSpeech = false
        message = "Checking microphone access…"
        let id = UUID()
        run = id
        activeProvider = selected
        processing = Task {
            let allowed = await AVAudioApplication.requestRecordPermission()
            guard id == run else { return }
            guard allowed else {
                fail("Microphone access is off. Allow CookPal to use the microphone in Settings.")
                return
            }
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
                try session.setActive(true)
                audioActive = true
                let ext = selected == .eleven ? "m4a" : "wav"
                let url = FileManager.default.temporaryDirectory.appendingPathComponent("cookpal-\(id.uuidString).\(ext)")
                recordingURL = url
                var settings: [String: Any] = [AVSampleRateKey: 16_000, AVNumberOfChannelsKey: 1]
                if selected == .eleven {
                    settings[AVFormatIDKey] = kAudioFormatMPEG4AAC
                    settings[AVEncoderAudioQualityKey] = AVAudioQuality.high.rawValue
                } else {
                    settings[AVFormatIDKey] = kAudioFormatLinearPCM
                    settings[AVLinearPCMBitDepthKey] = 16
                    settings[AVLinearPCMIsFloatKey] = false
                }
                let recording = try AVAudioRecorder(url: url, settings: settings)
                recording.isMeteringEnabled = true
                recorder = recording
                guard recording.record() else {
                    fail("The microphone didn’t start. Check the input device and try again.")
                    return
                }
                phase = .listening
                message = "Listening…"
                monitor(id: id, onCommand: onCommand)
            } catch {
                fail("Couldn’t open the microphone. Check the input device and try again.")
            }
        }
    }

    private func monitor(id: UUID, onCommand: @escaping (VoiceCommand) -> Void) {
        meter = Task {
            let clock = ContinuousClock()
            let started = clock.now
            var latestSpeech: ContinuousClock.Instant?
            var firstSpeech: ContinuousClock.Instant?
            var recentLevels: [Float] = []
            var highest: Float = -160
            var consecutive = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard !Task.isCancelled, id == run, let recorder else { return }
                guard recorder.isRecording else { fail("Recording stopped. Try again."); return }
                recorder.updateMeters()
                let average = recorder.averagePower(forChannel: 0)
                let peak = recorder.peakPower(forChannel: 0)
                highest = max(highest, peak)
                recentLevels.append(average)
                if recentLevels.count > 24 { recentLevels.removeFirst() }
                // Estimate room noise even when steady background sound keeps the meter active.
                let sortedLevels = recentLevels.sorted()
                let noise = recentLevels.count >= 8 ? sortedLevels[sortedLevels.count / 5] : -61
                let threshold = max(-57, noise + 8)
                let speech = average > threshold || (average > threshold - 12 && peak > threshold + 6)
                if speech {
                    consecutive += 1
                    if consecutive >= 2 || detectedSpeech {
                        if firstSpeech == nil { firstSpeech = clock.now }
                        latestSpeech = clock.now
                        detectedSpeech = true
                    }
                } else {
                    consecutive = 0
                }
                let elapsed = started.duration(to: clock.now)
                if let latestSpeech, latestSpeech.duration(to: clock.now) >= .milliseconds(800) {
                    finish(onCommand: onCommand)
                    return
                }
                if !detectedSpeech && elapsed >= .seconds(18) {
                    if highest > -66 { finish(onCommand: onCommand) }
                    else { fail("No microphone sound reached CookPal. Check your Mac or iPad microphone input and try again.") }
                    return
                }
                if let firstSpeech, firstSpeech.duration(to: clock.now) >= .seconds(5) {
                    finish(onCommand: onCommand)
                    return
                }
            }
        }
    }

    private func finish(onCommand: @escaping (VoiceCommand) -> Void) {
        guard phase == .listening, let url = recordingURL else { return }
        stopCapture()
        phase = .processing
        message = "Checking command…"
        let id = run
        if activeProvider == .eleven {
            guard let key = VoiceKey.read() else {
                fail("Add your ElevenLabs key in Voice settings and try again.")
                return
            }
            processing = Task {
                do {
                    let text = try await ElevenLabsSpeech.transcription(audio: Data(contentsOf: url), key: key)
                    guard id == run else { return }
                    accept(text, onCommand: onCommand)
                } catch {
                    guard id == run else { return }
                    fail(error.localizedDescription)
                }
            }
        } else {
            processing = Task {
                let text = await Task.detached(priority: .userInitiated) {
                    Self.localCommand(in: url)
                }.value
                guard id == run else { return }
                if let text, VoiceCommand.match(text) != nil {
                    accept(text, onCommand: onCommand)
                    return
                }
                let status = await withCheckedContinuation { continuation in
                    SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
                }
                guard id == run else { return }
                guard status == .authorized else {
                    fail("Try ‘Show my groceries’, or allow Speech Recognition in Settings for more phrases.")
                    return
                }
                let attempts = appleAttempts()
                recognise(url, id: id, attempts: attempts[...], onCommand: onCommand)
            }
        }
    }

    nonisolated static func localCommand(in url: URL) -> String? {
        guard let directory = Bundle.main.resourceURL?.appendingPathComponent("Assets/Voice"),
              let file = try? AVAudioFile(forReading: url, commonFormat: .pcmFormatInt16, interleaved: false),
              file.processingFormat.channelCount == 1, file.processingFormat.sampleRate == 16_000,
              file.length > 0, file.length < 16_000 * 40,
              let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)),
              (try? file.read(into: buffer)) != nil, let samples = buffer.int16ChannelData?[0] else { return nil }
        guard let result = cookpal_command(directory.appendingPathComponent("en-us").path,
                                           directory.appendingPathComponent("commands.dict").path,
                                           directory.appendingPathComponent("commands.kws").path,
                                           samples, Int(buffer.frameLength)) else { return nil }
        defer { free(result) }
        return String(cString: result).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private struct AppleAttempt {
        let recognizer: SFSpeechRecognizer
        let local: Bool
    }

    private func appleAttempts() -> [AppleAttempt] {
        var locales = ["en-GB", "en-US"]
        if let preferred = SFSpeechRecognizer()?.locale, preferred.language.languageCode?.identifier == "en" {
            locales.insert(preferred.identifier, at: 0)
        }
        var seen = Set<String>()
        let recognizers = locales.compactMap { identifier -> SFSpeechRecognizer? in
            guard seen.insert(identifier.replacingOccurrences(of: "_", with: "-")).inserted else { return nil }
            return SFSpeechRecognizer(locale: Locale(identifier: identifier))
        }
        var attempts = recognizers.filter(\.supportsOnDeviceRecognition).map { AppleAttempt(recognizer: $0, local: true) }
        if let online = recognizers.first(where: { $0.isAvailable }) {
            attempts.append(AppleAttempt(recognizer: online, local: false))
        }
        return attempts
    }

    private func recognise(_ url: URL, id: UUID, attempts: ArraySlice<AppleAttempt>, onCommand: @escaping (VoiceCommand) -> Void) {
        guard let attempt = attempts.first else {
            fail("Apple Speech is unavailable. Check your connection or try Voice settings.")
            return
        }
        timeout?.cancel()
        let attemptID = UUID()
        recognitionRun = attemptID
        recognition?.cancel()
        let recognizer = attempt.recognizer
        speechRecognizer = recognizer
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = attempt.local
        request.shouldReportPartialResults = true
        request.taskHint = .search
        request.contextualStrings = ["Show my groceries", "Next step", "Previous step", "Read this step", "Go home", "Call for help", "Start timer", "Appliances"]
        recognition = recognizer.recognitionTask(with: request) { [weak self] result, error in
            let value = result?.bestTranscription.formattedString
            let final = result?.isFinal == true
            let failure = error?.localizedDescription
            Task { @MainActor [weak self] in
                guard let self, id == run, attemptID == recognitionRun else { return }
                if let value, !value.isEmpty { heard = value }
                if final || failure != nil {
                    resolveApple(url, id: id, remaining: attempts.dropFirst(), failure: failure, onCommand: onCommand)
                }
            }
        }
        timeout = Task {
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, id == run, attemptID == recognitionRun else { return }
            resolveApple(url, id: id, remaining: attempts.dropFirst(), failure: "Recognition timed out.", onCommand: onCommand)
        }
    }

    private func resolveApple(_ url: URL, id: UUID, remaining: ArraySlice<AppleAttempt>, failure: String?, onCommand: @escaping (VoiceCommand) -> Void) {
        if !heard.isEmpty {
            accept(heard, onCommand: onCommand)
        } else if !remaining.isEmpty {
            recognise(url, id: id, attempts: remaining, onCommand: onCommand)
        } else if let failure {
            fail("Apple Speech: " + failure)
        } else {
            fail("No words were recognised. Check your microphone input and try again.")
        }
    }

    private func stopCapture() {
        meter?.cancel()
        recorder?.stop()
        recorder = nil
        if audioActive {
            try? AVAudioSession.sharedInstance().setActive(false)
            audioActive = false
        }
    }

    func accept(_ text: String, onCommand: (VoiceCommand) -> Void) {
        cancel()
        heard = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let command = VoiceCommand.match(heard) else {
            message = heard.isEmpty ? "I didn’t hear a command. Try again." : "I heard ‘\(heard)’. Try a command like ‘Show my groceries’."
            return
        }
        onCommand(command)
    }

    func readStepAloud(_ text: String) {
        if phase != .idle { cancel() }
        speak(text)
        narratingRecipeStep = true
    }

    func stopStepNarration() {
        guard narratingRecipeStep else { return }
        narrator.stopSpeaking(at: .immediate)
        narratingRecipeStep = false
    }

    func say(_ text: String) {
        narratingRecipeStep = false
        speak(text)
    }

    private func speak(_ text: String) {
        narrator.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        let line = AVSpeechUtterance(string: text)
        line.voice = AVSpeechSynthesisVoice(language: "en-GB")
        line.rate = AVSpeechUtteranceDefaultSpeechRate * 0.86
        narrator.speak(line)
    }

    func cancel() {
        run = UUID()
        recognitionRun = UUID()
        timeout?.cancel()
        processing?.cancel()
        stopCapture()
        recognition?.cancel()
        recognition = nil
        speechRecognizer = nil
        activeProvider = nil
        if let recordingURL { try? FileManager.default.removeItem(at: recordingURL) }
        recordingURL = nil
        phase = .idle
        message = ""
        heard = ""
        detectedSpeech = false
    }

    private func fail(_ explanation: String) {
        cancel()
        message = explanation
    }
}
