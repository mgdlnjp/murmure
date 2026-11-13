import Foundation

// MARK: - History

struct HistoryEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var date: Date
    var modeName: String?       // kept to read history written by older versions
    var appName: String?
    var raw: String
    var final: String
    var duration: Double        // seconds of audio

    var wordCount: Int { final.split(whereSeparator: \.isWhitespace).count }
}

// MARK: - Shortcut

/// A global shortcut. Either a Carbon hot key (keyCode + modifiers) or a lone
/// modifier key held down (e.g. right Option), detected via flagsChanged.
struct Shortcut: Codable, Hashable, Identifiable {
    var keyCode: UInt32
    var carbonModifiers: UInt32
    var label: String
    var modifierOnly: Bool = false

    var id: String { label }

    static let optionSpace = Shortcut(keyCode: 49, carbonModifiers: 0x0800, label: "⌥ Espace")

    /// Label shown in the interface, in the app's language (the stored label may be in another language).
    var displayLabel: String {
        if modifierOnly {
            switch keyCode {
            case 61: return L("⌥ droite (maintenir)", "Right ⌥ (hold)")
            case 54: return L("⌘ droite (maintenir)", "Right ⌘ (hold)")
            case 63: return L("fn (maintenir)", "fn (hold)")
            default: return label
            }
        }
        var s = ""
        if carbonModifiers & 0x1000 != 0 { s += "⌃" }
        if carbonModifiers & 0x0800 != 0 { s += "⌥" }
        if carbonModifiers & 0x0200 != 0 { s += "⇧" }
        if carbonModifiers & 0x0100 != 0 { s += "⌘" }
        let names: [UInt32: String] = [49: L("Espace", "Space"), 53: L("Échap", "Esc")]
        let key = names[keyCode] ?? String(label.split(separator: " ").last ?? "")
        return s.isEmpty ? key : "\(s) \(key)"
    }
    static let presets: [Shortcut] = [
        .optionSpace,
        Shortcut(keyCode: 49, carbonModifiers: 0x0100 | 0x0200, label: "⇧⌘ Espace"),
        Shortcut(keyCode: 49, carbonModifiers: 0x1000 | 0x0800, label: "⌃⌥ Espace"),
        Shortcut(keyCode: 61, carbonModifiers: 0, label: "⌥ droite (maintenir)", modifierOnly: true),
        Shortcut(keyCode: 54, carbonModifiers: 0, label: "⌘ droite (maintenir)", modifierOnly: true),
        Shortcut(keyCode: 63, carbonModifiers: 0, label: "fn (maintenir)", modifierOnly: true),
    ]
}

// MARK: - Persistence

enum AppPaths {
    static let support: URL = {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Murmure", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()
    static var history: URL { support.appendingPathComponent("history.json") }
    static var models: URL { support.appendingPathComponent("models", isDirectory: true) }
}

enum JSONFile {
    static func load<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(type, from: data)
    }

    static func save<T: Encodable>(_ value: T, to url: URL) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }
}

/// UserDefaults keys.
enum Pref {
    static let whisperModel = "whisperModel"
    static let llmBaseURL = "llmBaseURL"
    static let llmModel = "llmModel"
    static let shortcut = "shortcut"
    static let restoreClipboard = "restoreClipboard"
    static let autoPaste = "autoPaste"
    static let playSounds = "playSounds"
    static let vocabulary = "vocabulary"
    static let language = "language"
    static let onboarded = "onboarded"
    static let inputDeviceUID = "inputDeviceUID"
    static let keepMicWarm = "keepMicWarm"
    static let micGain = "micGain"
    static let autoNormalize = "autoNormalize"

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            whisperModel: WhisperModelInfo.recommended,
            llmBaseURL: "http://localhost:11434/v1",
            llmModel: "llama3.2",
            restoreClipboard: true,
            autoPaste: true,
            playSounds: true,
            vocabulary: "",
            language: "fr+en",
            keepMicWarm: true,
            micGain: 1.0,
            autoNormalize: true,
        ])
    }
}
