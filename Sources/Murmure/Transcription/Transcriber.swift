import Foundation
import WhisperKit

struct WhisperModelInfo: Identifiable, Hashable {
    let id: String          // WhisperKit variant name (argmaxinc/whisperkit-coreml)
    let name: String
    let size: String
    let note: String

    /// Parakeet: by far the fastest on Apple Silicon, at Whisper Large accuracy.
    static let recommended = Parakeet.id

    static let all: [WhisperModelInfo] = [
        .init(id: Parakeet.id, name: "Parakeet Ultra", size: L("≈ 630 Mo", "≈ 630 MB"),
              note: L("Le plus rapide : texte quasi instantané, très précis, 25 langues européennes",
                      "Fastest: near-instant text, very accurate, 25 European languages")),
        .init(id: "openai_whisper-base", name: "Base", size: L("≈ 140 Mo", "≈ 140 MB"),
              note: L("Ultra rapide, précision correcte", "Ultra fast, decent accuracy")),
        .init(id: "openai_whisper-small", name: "Small", size: L("≈ 480 Mo", "≈ 480 MB"),
              note: L("Bon compromis pour les configurations modestes", "A good balance for modest hardware")),
        .init(id: "openai_whisper-large-v3-v20240930_626MB", name: L("Large v3 Turbo (compressé)", "Large v3 Turbo (compressed)"), size: L("≈ 630 Mo", "≈ 630 MB"),
              note: L("Très précis, rapide", "Very accurate, fast")),
        .init(id: "openai_whisper-large-v3-v20240930_turbo", name: "Large v3 Turbo", size: L("≈ 1,6 Go", "≈ 1.6 GB"),
              note: L("Précision maximale", "Maximum accuracy")),
    ]
}

/// A model added by the user: downloaded from a Hugging Face repo
/// (WhisperKit Core ML format) or imported from a local folder.
struct CustomModel: Codable, Hashable, Identifiable {
    var id: String              // "custom:<uuid>"
    var name: String
    var repo: String?           // nil = imported from disk
    var variant: String?
    var relativePath: String    // folder, relative to AppPaths.models

    static func isCustom(_ id: String) -> Bool { id.hasPrefix("custom:") }
}

enum ModelImportError: LocalizedError {
    case notWhisperKit
    var errorDescription: String? {
        "Ce dossier n'est pas un modèle WhisperKit (il doit contenir AudioEncoder.mlmodelc, TextDecoder.mlmodelc et MelSpectrogram.mlmodelc)."
    }
}

enum ModelState: Equatable {
    case notLoaded
    case downloading
    case loading
    case ready
    case failed(String)
}

enum TranscriberError: LocalizedError {
    case notReady
    case missingFiles
    var errorDescription: String? {
        switch self {
        case .notReady: return L("Le modèle vocal n'est pas chargé.", "The voice model isn't loaded.")
        case .missingFiles: return L("Les fichiers de ce modèle sont introuvables.", "This model's files can't be found.")
        }
    }
}

/// Wraps WhisperKit: download, load and transcribe.
@MainActor
final class Transcriber: ObservableObject {
    @Published private(set) var state: ModelState = .notLoaded
    @Published private(set) var progress: Double = 0
    @Published private(set) var loadedModel: String?

    @Published private(set) var customModels: [CustomModel] = []

    private var kit: WhisperKit?
    private var parakeet: ParakeetSession?
    private static let customKey = "customModels"

    /// Last time the model ran (a dictation or a warm-up).
    private var lastUse = Date()
    private var warming: Task<Void, Never>?

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.customKey),
           let list = try? JSONDecoder().decode([CustomModel].self, from: data) {
            customModels = list
        }
    }

    private func saveCustom() {
        if let data = try? JSONEncoder().encode(customModels) {
            UserDefaults.standard.set(data, forKey: Self.customKey)
        }
    }

    func displayName(_ id: String) -> String {
        customModels.first { $0.id == id }?.name ?? WhisperModelInfo.all.first { $0.id == id }?.name ?? id
    }

    /// Registers a model from a Hugging Face repo; it is downloaded on first use.
    func addRemote(repo: String, variant: String) -> CustomModel {
        let repo = repo.trimmingCharacters(in: .whitespaces)
        let variant = variant.trimmingCharacters(in: .whitespaces)
        if let existing = customModels.first(where: { $0.repo == repo && $0.variant == variant }) { return existing }
        let model = CustomModel(id: "custom:\(UUID().uuidString)", name: variant, repo: repo, variant: variant,
                                relativePath: "models/\(repo)/\(variant)")
        customModels.append(model)
        saveCustom()
        return model
    }

    /// Copies a local WhisperKit model folder into Murmure's data folder.
    func importFolder(_ source: URL) throws -> CustomModel {
        let fm = FileManager.default
        for part in ["AudioEncoder.mlmodelc", "TextDecoder.mlmodelc", "MelSpectrogram.mlmodelc"] {
            guard fm.fileExists(atPath: source.appendingPathComponent(part).path) else {
                throw ModelImportError.notWhisperKit
            }
        }
        let uuid = UUID().uuidString
        let relative = "custom/\(uuid)"
        let destination = AppPaths.models.appendingPathComponent(relative, isDirectory: true)
        try fm.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
        try fm.copyItem(at: source, to: destination)
        let model = CustomModel(id: "custom:\(uuid)", name: source.lastPathComponent, repo: nil, variant: nil,
                                relativePath: relative)
        customModels.append(model)
        saveCustom()
        return model
    }

    var isReady: Bool { state == .ready && (kit != nil || parakeet != nil) }

    /// Where WhisperKit's Hub client stores a given variant.
    func folder(for variant: String) -> URL {
        if Parakeet.isParakeet(variant) { return Parakeet.directory }
        if let custom = customModels.first(where: { $0.id == variant }) {
            return AppPaths.models.appendingPathComponent(custom.relativePath, isDirectory: true)
        }
        return AppPaths.models
            .appendingPathComponent("models/argmaxinc/whisperkit-coreml", isDirectory: true)
            .appendingPathComponent(variant, isDirectory: true)
    }

    func isDownloaded(_ variant: String) -> Bool {
        if Parakeet.isParakeet(variant) { return Parakeet.isDownloaded() }
        let encoder = folder(for: variant).appendingPathComponent("AudioEncoder.mlmodelc")
        return FileManager.default.fileExists(atPath: encoder.path)
    }

    func load(_ variant: String) async {
        guard state != .downloading, state != .loading else { return }
        kit = nil
        await releaseParakeet()
        loadedModel = nil
        progress = 0
        if Parakeet.isParakeet(variant) {
            await loadParakeet()
            return
        }
        do {
            let folder: URL
            if isDownloaded(variant) {
                folder = self.folder(for: variant)
            } else {
                state = .downloading
                let custom = customModels.first { $0.id == variant }
                if let custom, custom.repo == nil { throw TranscriberError.missingFiles }
                folder = try await WhisperKit.download(
                    variant: custom?.variant ?? variant,
                    downloadBase: AppPaths.models,
                    from: custom?.repo ?? "argmaxinc/whisperkit-coreml",
                    progressCallback: { progress in
                        let fraction = progress.fractionCompleted
                        Task { @MainActor in self.progress = fraction }
                    })
            }
            state = .loading
            let config = WhisperKitConfig(
                modelFolder: folder.path,
                tokenizerFolder: AppPaths.models,
                verbose: false,
                logLevel: .error,
                prewarm: true,
                load: true,
                download: false)
            kit = try await WhisperKit(config)
            lastUse = Date()
            loadedModel = variant
            state = .ready
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    private func loadParakeet() async {
        state = Parakeet.isDownloaded() ? .loading : .downloading
        do {
            let session = try await Parakeet.load { fraction in
                Task { @MainActor in
                    self.progress = fraction
                    if fraction >= 1, self.state == .downloading { self.state = .loading }
                }
            }
            parakeet = session
            lastUse = Date()
            loadedModel = Parakeet.id
            state = .ready
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    private func releaseParakeet() async {
        let session = parakeet
        parakeet = nil
        await session?.release()
    }

    func delete(_ variant: String) {
        if Parakeet.isParakeet(variant), parakeet != nil {
            let session = parakeet
            parakeet = nil
            Task { await session?.release() }
        }
        if loadedModel == variant {
            kit = nil
            loadedModel = nil
            state = .notLoaded
        }
        try? FileManager.default.removeItem(at: folder(for: variant))
    }

    /// Deletes the files and forgets a custom model.
    func remove(_ model: CustomModel) {
        delete(model.id)
        customModels.removeAll { $0.id == model.id }
        saveCustom()
    }

    /// When the Mac has been idle or asleep, macOS moves the model's memory to disk, and the
    /// next transcription waits seconds for it to come back. A silent one-second inference,
    /// started when recording starts or when the Mac wakes up, brings it back while you speak.
    func warmUp(ifIdleFor seconds: TimeInterval = 60) {
        guard isReady, warming == nil, Date().timeIntervalSince(lastUse) > seconds else { return }
        lastUse = Date()
        let parakeet = self.parakeet, kit = self.kit
        warming = Task {
            let silence = [Float](repeating: 0, count: 16_000)
            if let parakeet {
                _ = try? await parakeet.transcribe(silence)
            } else if let kit {
                var options = DecodingOptions()
                options.withoutTimestamps = true
                _ = try? await kit.transcribe(audioArray: silence, decodeOptions: options)
            }
            self.warming = nil
        }
    }

    /// - Parameters:
    ///   - languages: Whisper language codes the user may speak. Empty = any language
    ///     (Whisper detects it); one = that language; several = detect among them only.
    ///     Speech is always transcribed in the language it was spoken in, never translated.
    ///   - vocabulary: words to bias the decoder towards (names, jargon).
    func transcribe(_ samples: [Float], languages: [String], vocabulary: String) async throws -> String {
        // A warm-up still running uses the same model: let it finish first (it is what brings
        // the model back into memory, so the dictation itself then runs at full speed).
        await warming?.value
        lastUse = Date()
        defer { lastUse = Date() }
        // Parakeet detects the language itself and has no prompt: languages/vocabulary don't apply.
        if let parakeet {
            return HallucinationFilter.clean(try await parakeet.transcribe(samples))
        }
        guard let kit else { throw TranscriberError.notReady }

        var language: String? = languages.count == 1 ? languages[0] : nil
        if languages.count > 1 {
            // Restricting detection to the expected languages avoids Whisper picking a
            // neighbouring language on short sentences.
            if let (_, probs) = try? await kit.detectLangauge(audioArray: samples) {
                language = languages.max { (probs[$0] ?? -.infinity) < (probs[$1] ?? -.infinity) }
            }
        }

        var options = DecodingOptions()
        options.task = .transcribe
        options.language = language
        options.detectLanguage = (language == nil)
        options.usePrefillPrompt = (language != nil)
        options.temperature = 0
        options.skipSpecialTokens = true
        options.withoutTimestamps = true

        let vocab = vocabulary.trimmingCharacters(in: .whitespacesAndNewlines)
        if !vocab.isEmpty, let tokenizer = kit.tokenizer {
            options.promptTokens = tokenizer.encode(text: " " + vocab)
                .filter { $0 < tokenizer.specialTokens.specialTokenBegin }
            options.usePrefillPrompt = true
        }

        let results = try await kit.transcribe(audioArray: samples, decodeOptions: options)
        let text = results.map(\.text).joined(separator: " ")
        return HallucinationFilter.clean(text)
    }
}

/// Whisper tends to invent stock phrases on silence / noise (especially in French).
enum HallucinationFilter {
    private static let phrases = [
        "Sous-titres réalisés par la communauté d'Amara.org",
        "Sous-titrage Société Radio-Canada",
        "Sous-titrage ST' 501",
        "Merci d'avoir regardé cette vidéo",
        "Merci d'avoir regardé",
        "Abonnez-vous",
        "Thank you for watching",
        "Thanks for watching",
    ]

    static func clean(_ text: String) -> String {
        var t = text
        // Remove leftover <|special|> tokens and [bracketed] sound annotations.
        t = t.replacingOccurrences(of: #"<\|[^|]*\|>"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\[[^\]]*\]|\((musique|rires|applaudissements)\)"#,
                                   with: "", options: [.regularExpression, .caseInsensitive])
        for p in phrases {
            t = t.replacingOccurrences(of: p, with: "", options: .caseInsensitive)
        }
        t = t.replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
        t = t.trimmingCharacters(in: .whitespacesAndNewlines)
        // A lone punctuation mark or "..." is noise.
        if t.trimmingCharacters(in: .punctuationCharacters).isEmpty { return "" }
        return t
    }
}
