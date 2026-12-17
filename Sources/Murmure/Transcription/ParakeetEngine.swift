import FluidAudio
import Foundation

/// Parakeet (NVIDIA) through FluidAudio: Core ML on the Neural Engine, fully on-device.
/// Non-autoregressive: a few hundred milliseconds for a dictation, where Whisper takes seconds.
/// 25 European languages, detected automatically (never translated), punctuation included.
enum Parakeet {
    static let id = "parakeet-ultra"

    static func isParakeet(_ id: String) -> Bool { id == Self.id }

    /// FluidAudio's standard cache (~/Library/Application Support/FluidAudio), shared with its tools.
    static var directory: URL {
        AsrModels.defaultCacheDirectory(for: .ultra)
    }

    static func isDownloaded() -> Bool {
        AsrModels.modelsExist(at: directory, version: .ultra)
    }

    /// Downloads the model if needed, then loads and warms it.
    static func load(progress: @escaping @Sendable (Double) -> Void) async throws -> ParakeetSession {
        let models = try await AsrModels.downloadAndLoad(
            to: directory,
            version: .ultra,
            progressHandler: { update in progress(update.fractionCompleted) })
        let manager = AsrManager(config: .default)
        try await manager.loadModels(models)
        let session = ParakeetSession(manager: manager)
        // First inference compiles the Neural Engine plan: do it now, not on the first dictation.
        _ = try? await session.transcribe([Float](repeating: 0, count: 16_000))
        return session
    }
}

/// A loaded Parakeet model, ready to transcribe 16 kHz mono samples.
final class ParakeetSession: Sendable {
    private let manager: AsrManager

    init(manager: AsrManager) {
        self.manager = manager
    }

    func transcribe(_ samples: [Float]) async throws -> String {
        var state = TdtDecoderState.make(decoderLayers: await manager.decoderLayerCount)
        let result = try await manager.transcribe(samples, decoderState: &state)
        return result.text
    }

    func release() async {
        await manager.cleanup()
    }
}
