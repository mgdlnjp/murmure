import AppKit
import Combine
import SwiftUI

enum DictationStatus: Equatable {
    case idle
    case recording
    case transcribing
    case error(String)
}

enum AppSection: String, CaseIterable, Identifiable {
    case history
    case model
    case settings

    var id: Self { self }

    var title: String {
        switch self {
        case .history: return L("Historique", "History")
        case .model: return L("Modèle vocal", "Voice model")
        case .settings: return L("Réglages", "Settings")
        }
    }

    var icon: String {
        switch self {
        case .history: return "clock.arrow.circlepath"
        case .model: return "waveform"
        case .settings: return "gearshape"
        }
    }
}

/// Spoken languages offered in the settings (Whisper codes).
/// Stored as "auto", a single code ("fr") or several codes joined by "+" ("fr+en").
enum SpokenLanguage {
    static let all: [(code: String, name: String)] = [
        ("fr", L("Français", "French")), ("en", L("Anglais", "English")), ("es", L("Espagnol", "Spanish")),
        ("de", L("Allemand", "German")), ("it", L("Italien", "Italian")), ("pt", L("Portugais", "Portuguese")),
        ("nl", L("Néerlandais", "Dutch")),
    ]
    static let automatic = "auto"
    static let frenchAndEnglish = "fr+en"

    /// Codes to pass to the transcriber (empty = any language).
    static func codes(for stored: String) -> [String] {
        stored == automatic ? [] : stored.split(separator: "+").map(String.init)
    }
}

/// Central state + the dictation pipeline:
/// hotkey → record → Whisper → paste → history.
@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var status: DictationStatus = .idle
    @Published var notice: String?
    @Published var history: [HistoryEntry] = [] {
        didSet { JSONFile.save(history, to: AppPaths.history) }
    }
    @Published var levels: [Float] = Array(repeating: 0, count: 28)
    @Published var recordingStart: Date?
    @Published var shortcut: Shortcut = .optionSpace
    @Published var micGranted = AudioRecorder.isAuthorized
    @Published var axGranted = Permissions.accessibilityGranted
    @Published var section: AppSection? = .history

    let transcriber = Transcriber()
    private let recorder = AudioRecorder()
    private var pressDate: Date?
    private var targetApp: String?
    private var processingTask: Task<Void, Never>?
    private var noticeTask: Task<Void, Never>?
    private var permissionTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private var bootstrapped = false

    private init() {}

    var menuBarSymbol: String {
        switch status {
        case .idle: return "waveform"
        case .recording: return "waveform.circle.fill"
        case .transcribing: return "ellipsis.circle"
        case .error: return "exclamationmark.triangle"
        }
    }

    var isBusy: Bool { status == .transcribing }

    // MARK: - Lifecycle

    func bootstrap() {
        guard !bootstrapped else { return }
        bootstrapped = true
        Pref.registerDefaults()

        history = JSONFile.load([HistoryEntry].self, from: AppPaths.history) ?? []
        if let data = UserDefaults.standard.data(forKey: Pref.shortcut),
           let saved = try? JSONDecoder().decode(Shortcut.self, from: data) {
            shortcut = saved
        }

        recorder.onLevel = { rms in
            Task { @MainActor in AppState.shared.pushLevel(rms) }
        }

        let hotkeys = HotkeyManager.shared
        hotkeys.install()
        hotkeys.onPress = { Task { @MainActor in AppState.shared.hotkeyDown() } }
        hotkeys.onRelease = { Task { @MainActor in AppState.shared.hotkeyUp() } }
        hotkeys.onEscape = { Task { @MainActor in AppState.shared.cancel() } }
        hotkeys.onInterrupted = { Task { @MainActor in AppState.shared.hotkeyInterrupted() } }
        hotkeys.register(shortcut)

        // The HUD follows the dictation status.
        $status.combineLatest($notice)
            .receive(on: RunLoop.main)
            .sink { status, notice in
                HUDController.shared.setVisible(status != .idle || notice != nil)
            }
            .store(in: &cancellables)

        // Permissions can be granted in System Settings at any time: poll for it.
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in
            Task { @MainActor in AppState.shared.refreshPermissions() }
        }

        let variant = UserDefaults.standard.string(forKey: Pref.whisperModel) ?? WhisperModelInfo.recommended
        if transcriber.isDownloaded(variant) {
            Task { await transcriber.load(variant) }
        }

        // Audio settings: apply now, whenever they change, and after the Mac wakes up.
        applyAudioSettings()
        NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .sink { _ in AppState.shared.applyAudioSettings() }
            .store(in: &cancellables)
        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)
            .delay(for: .seconds(2), scheduler: RunLoop.main)
            .sink { _ in
                AppState.shared.applyAudioSettings(reopen: true)
                AppState.shared.transcriber.warmUp()
            }
            .store(in: &cancellables)
    }

    private var keepMicWarm: Bool { UserDefaults.standard.bool(forKey: Pref.keepMicWarm) }
    private var preferredDeviceUID: String { UserDefaults.standard.string(forKey: Pref.inputDeviceUID) ?? "" }

    /// Gain + "always ready" microphone. Opening a USB mic can take seconds,
    /// so warm-up happens off the main thread.
    /// - Parameter reopen: close and reopen the warm microphone (after the Mac wakes up,
    ///   a session can keep "running" without delivering any audio).
    func applyAudioSettings(reopen: Bool = false) {
        recorder.setGain(1)
        guard !isRecordingOrBusy else { return }
        let recorder = self.recorder
        let uid = preferredDeviceUID
        if keepMicWarm, AudioRecorder.isAuthorized {
            DispatchQueue.global(qos: .userInitiated).async { try? recorder.warmUp(preferredUID: uid, force: reopen) }
        } else {
            DispatchQueue.global(qos: .utility).async { recorder.coolDown() }
        }
    }

    private var isRecordingOrBusy: Bool { status == .recording || isBusy }

    func refreshPermissions() {
        let mic = AudioRecorder.isAuthorized
        if mic != micGranted {
            micGranted = mic
            if mic { applyAudioSettings() }
        }
        let ax = Permissions.accessibilityGranted
        if ax != axGranted {
            axGranted = ax
            // Global event monitors only work once trusted: re-install them.
            if ax { HotkeyManager.shared.register(shortcut) }
        }
    }

    func setShortcut(_ new: Shortcut) {
        shortcut = new
        if let data = try? JSONEncoder().encode(new) {
            UserDefaults.standard.set(data, forKey: Pref.shortcut)
        }
        HotkeyManager.shared.register(new)
        if new.modifierOnly, !Permissions.accessibilityGranted {
            Permissions.requestAccessibility()
        }
    }

    func useModel(_ variant: String) {
        UserDefaults.standard.set(variant, forKey: Pref.whisperModel)
        Task { await transcriber.load(variant) }
    }

    // MARK: - Hotkey logic
    //
    // Regular shortcut: tap = start, tap again = stop (toggle);
    //                   hold > 0.4 s then release = stop (push-to-talk).
    // Modifier-only shortcut: hold-to-talk only (a quick tap is ignored).

    func hotkeyDown() {
        switch status {
        case .idle, .error:
            pressDate = Date()
            startRecording()
        case .recording:
            pressDate = nil
            stopAndProcess()
        case .transcribing:
            break
        }
    }

    func hotkeyUp() {
        guard status == .recording, let start = pressDate else { return }
        pressDate = nil
        let held = Date().timeIntervalSince(start)
        if shortcut.modifierOnly {
            if held < 0.3 { cancel() } else { stopAndProcess() }
        } else if held > 0.4 {
            stopAndProcess()
        }
    }

    func hotkeyInterrupted() {
        if status == .recording, shortcut.modifierOnly { cancel() }
    }

    func toggleFromMenu() {
        pressDate = nil
        if status == .recording { stopAndProcess() } else if !isBusy { startRecording() }
    }

    // MARK: - Pipeline

    func startRecording() {
        guard transcriber.isReady else {
            let preparing = transcriber.state == .downloading || transcriber.state == .loading
            flashError(preparing ? L("Modèle vocal en préparation…", "Voice model is getting ready…") : L("Choisis d'abord un modèle vocal", "Choose a voice model first"))
            if !preparing { WindowManager.shared.showMain(section: .model) }
            return
        }
        guard AudioRecorder.isAuthorized else {
            Task {
                if await AudioRecorder.requestPermission() {
                    micGranted = true
                    showNotice(L("Micro autorisé, relance la dictée", "Microphone allowed, start dictating again"))
                } else {
                    flashError(L("Accès au micro refusé", "Microphone access denied"))
                    Permissions.openMicrophoneSettings()
                }
            }
            return
        }

        targetApp = ContextReader.frontmostAppName()

        do {
            try recorder.start(preferredUID: preferredDeviceUID)
        } catch {
            flashError(error.localizedDescription)
            return
        }
        // Bring the model back into memory while the user speaks (slow after sleep or idle).
        transcriber.warmUp()
        notice = nil
        levels = Array(repeating: 0, count: levels.count)
        recordingStart = Date()
        status = .recording
        HotkeyManager.shared.setEscapeEnabled(true)
        Sounds.start()
    }

    func stopAndProcess() {
        guard status == .recording else { return }
        var samples = recorder.stop(keepWarm: keepMicWarm)
        recordingStart = nil
        Sounds.stop()

        let duration = Double(samples.count) / 16_000
        let peak = samples.reduce(Float(0)) { max($0, abs($1)) }
        guard duration >= 0.4 + AudioRecorder.preRollSeconds else { finish(notice: nil); return }
        guard peak > 0.01 else {
            finish(notice: L("Aucun son capté (\(recorder.deviceName ?? "micro")) · Réglages › Micro", "No sound picked up (\(recorder.deviceName ?? "microphone")) · Settings › Microphone"))
            return
        }

        if UserDefaults.standard.bool(forKey: Pref.autoNormalize) {
            samples = AudioRecorder.normalize(samples)
        }
        status = .transcribing
        let stored = UserDefaults.standard.string(forKey: Pref.language) ?? SpokenLanguage.frenchAndEnglish
        let languages = SpokenLanguage.codes(for: stored)
        let app = targetApp

        processingTask = Task {
            do {
                let text = try await transcriber.transcribe(samples, languages: languages, vocabulary: "")
                try Task.checkCancellation()
                guard !text.isEmpty else { finish(notice: L("Aucune parole reconnue", "No speech recognized")); return }

                deliver(text)
                let notice: String? = axGranted ? nil : L("Copié ! Autorise l'Accessibilité pour coller tout seul", "Copied! Allow Accessibility to paste automatically")
                history.insert(HistoryEntry(date: Date(), modeName: nil, appName: app,
                                            raw: text, final: text, duration: duration), at: 0)
                if history.count > 500 { history.removeLast(history.count - 500) }
                finish(notice: notice)
            } catch is CancellationError {
                // cancelled by the user
            } catch {
                flashError(error.localizedDescription)
            }
        }
    }

    func cancel() {
        if status == .recording { _ = recorder.stop(keepWarm: keepMicWarm) }
        processingTask?.cancel()
        processingTask = nil
        recordingStart = nil
        pressDate = nil
        HotkeyManager.shared.setEscapeEnabled(false)
        status = .idle
    }

    private func deliver(_ text: String) {
        let d = UserDefaults.standard
        Paster.paste(text, autoPaste: d.bool(forKey: Pref.autoPaste),
                     restoreClipboard: d.bool(forKey: Pref.restoreClipboard))
    }

    private func finish(notice: String?) {
        HotkeyManager.shared.setEscapeEnabled(false)
        processingTask = nil
        status = .idle
        if let notice { showNotice(notice) }
    }

    private func flashError(_ message: String) {
        Sounds.error()
        HotkeyManager.shared.setEscapeEnabled(false)
        processingTask = nil
        status = .error(message)
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            if case .error = status { status = .idle }
        }
    }

    func showNotice(_ message: String) {
        notice = message
        noticeTask?.cancel()
        noticeTask = Task {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if !Task.isCancelled { notice = nil }
        }
    }

    private func pushLevel(_ rms: Float) {
        guard status == .recording else { return }
        levels.removeFirst()
        levels.append(min(1, rms.squareRoot() * 2.2))
    }

    // MARK: - History helpers

    func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        showNotice(L("Copié", "Copied"))
    }

    func deleteHistory(_ entry: HistoryEntry) {
        history.removeAll { $0.id == entry.id }
    }

    /// Typing at ~40 words/min vs. the time actually spent speaking.
    static func minutesSaved(_ entries: [HistoryEntry]) -> Int {
        let words = entries.reduce(0) { $0 + $1.wordCount }
        let typing = Double(words) / 40.0
        let speaking = entries.reduce(0) { $0 + $1.duration } / 60.0
        return max(0, Int((typing - speaking).rounded()))
    }
}
