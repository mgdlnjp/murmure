import AppKit
import ServiceManagement
import SwiftUI

// MARK: - Window

struct MainWindow: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        HStack(spacing: 0) {
            Sidebar()
                .frame(width: 216)
            Rectangle().fill(Brand.hairline).frame(width: 1)
            ZStack(alignment: .top) {
                Brand.canvas
                ScrollView {
                    Group {
                        switch state.section ?? .history {
                        case .model: ModelPane()
                        case .history: HistoryPane()
                        case .settings: SettingsPane()
                        }
                    }
                    .padding(.horizontal, 36)
                    .padding(.top, 44)
                    .padding(.bottom, 36)
                    .frame(maxWidth: 780, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(state.section)
                    .transition(.opacity.combined(with: .offset(y: 6)))
                }
                .scrollContentBackground(.hidden)
                // Draggable strip under the transparent title bar.
                WindowDragArea().frame(height: 30)
            }
            .animation(.easeOut(duration: 0.18), value: state.section)
        }
        .ignoresSafeArea()
        .tint(Brand.accent)
        .frame(minWidth: 780, minHeight: 520)
    }
}

// MARK: - Sidebar

struct Sidebar: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var transcriber: Transcriber

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WindowDragArea().frame(height: 46)

            HStack(spacing: 10) {
                BrandMark(size: 30)
                VStack(alignment: .leading, spacing: 0) {
                    Text("Murmure").font(.system(size: 15, weight: .bold)).tracking(-0.3)
                    Text(L("Dictée vocale", "Voice dictation")).font(.system(size: 11)).foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 22)

            VStack(spacing: 2) {
                ForEach(AppSection.allCases) { section in
                    SidebarItem(section: section, selected: (state.section ?? .history) == section) {
                        state.section = section
                    }
                }
            }
            .padding(.horizontal, 10)

            Spacer()
        }
        .background(VisualEffect(material: .sidebar))
    }
}

struct SidebarItem: View {
    let section: AppSection
    let selected: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: section.icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(selected ? AnyShapeStyle(Brand.gradient) : AnyShapeStyle(Color.secondary))
                    .frame(width: 18)
                Text(section.title)
                    .font(.system(size: 13, weight: selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Color.primary : Color.primary.opacity(0.8))
                Spacer()
            }
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(selected ? Brand.accent.opacity(0.13) : Color.primary.opacity(hovering ? 0.05 : 0))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.12), value: hovering)
    }
}

// MARK: - Model

struct ModelPane: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var transcriber: Transcriber
    @AppStorage(Pref.whisperModel) private var selected = WhisperModelInfo.recommended

    private var busy: Bool { transcriber.state == .downloading || transcriber.state == .loading }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            PaneHeader(title: L("Modèle vocal", "Voice model"))

            Card(padding: 6) {
                VStack(spacing: 0) {
                    ForEach(Array(WhisperModelInfo.all.enumerated()), id: \.element.id) { index, info in
                        if index > 0 { RowDivider().padding(.horizontal, 12) }
                        modelRow(info)
                    }
                }
            }

        }
    }

    private func modelRow(_ info: WhisperModelInfo) -> some View {
        let active = transcriber.loadedModel == info.id
        return HStack(alignment: .center, spacing: 14) {
            IconBadge(symbol: "waveform", size: 34, prominent: active)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 7) {
                    Text(info.name).font(.system(size: 13.5, weight: .semibold))
                    Tag(text: info.size, tint: .secondary)
                    if info.id == WhisperModelInfo.recommended { Tag(text: L("Recommandé", "Recommended"), icon: "star.fill") }
                }
                Text(info.note).font(.system(size: 12)).foregroundStyle(.secondary)
                if info.id == selected { ModelStatus() }
            }
            Spacer(minLength: 12)
            if active {
                Tag(text: L("Actif", "Active"), tint: Brand.success, icon: "checkmark")
            } else {
                HStack(spacing: 6) {
                    if transcriber.isDownloaded(info.id) {
                        Button { transcriber.delete(info.id) } label: { Image(systemName: "trash") }
                            .buttonStyle(.ghostDestructive).help(L("Supprimer", "Delete")).disabled(busy)
                    }
                    Button(transcriber.isDownloaded(info.id) ? L("Utiliser", "Use") : L("Télécharger", "Download")) {
                        selected = info.id
                        state.useModel(info.id)
                    }
                    .buttonStyle(.primary)
                    .disabled(busy)
                }
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 12)
    }
}

/// Download / loading / error state of the selected model.
struct ModelStatus: View {
    @EnvironmentObject private var transcriber: Transcriber

    var body: some View {
        switch transcriber.state {
        case .downloading:
            HStack(spacing: 8) {
                BrandProgress(value: transcriber.progress).frame(maxWidth: 220)
                Text("\(Int(transcriber.progress * 100)) %").font(.system(size: 11).monospacedDigit()).foregroundStyle(.secondary)
            }
            .padding(.top, 2)
        case .loading:
            HStack(spacing: 6) {
                ProgressView().controlSize(.mini)
                Text(L("Préparation… (1 à 3 min la première fois)", "Preparing… (1 to 3 min the first time)")).font(.system(size: 11)).foregroundStyle(.secondary)
            }
        case .failed(let error):
            Text(L("Erreur : \(error)", "Error: \(error)")).font(.system(size: 11)).foregroundStyle(Brand.danger)
        default:
            EmptyView()
        }
    }
}

// MARK: - History

struct HistoryPane: View {
    @EnvironmentObject private var state: AppState
    @State private var query = ""
    @State private var confirmClear = false

    private var filtered: [HistoryEntry] {
        guard !query.isEmpty else { return state.history }
        return state.history.filter {
            $0.final.localizedCaseInsensitiveContains(query) || $0.raw.localizedCaseInsensitiveContains(query)
        }
    }

    /// Entries grouped by day, most recent first.
    private var groups: [(day: Date, entries: [HistoryEntry])] {
        let calendar = Calendar.current
        var result: [(Date, [HistoryEntry])] = []
        for entry in filtered {
            let day = calendar.startOfDay(for: entry.date)
            if let last = result.last, last.0 == day {
                result[result.count - 1].1.append(entry)
            } else {
                result.append((day, [entry]))
            }
        }
        return result.map { (day: $0.0, entries: $0.1) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                PaneHeader(title: L("Historique", "History"))
                Spacer()
                if !state.history.isEmpty {
                    Button(L("Tout effacer", "Clear all"), role: .destructive) { confirmClear = true }
                        .buttonStyle(.destructiveSecondary)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                SearchField(placeholder: L("Rechercher dans tes dictées", "Search your dictations"), text: $query)
                Text(L("\(state.history.count) dictée\(state.history.count > 1 ? "s" : "") stockée\(state.history.count > 1 ? "s" : "") au total", "\(state.history.count) dictation\(state.history.count == 1 ? "" : "s") stored in total"))
                    .font(.system(size: 12)).foregroundStyle(.secondary)
                    .padding(.leading, 2)
            }

            if filtered.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: state.history.isEmpty ? "waveform" : "magnifyingglass")
                        .font(.system(size: 26, weight: .light)).foregroundStyle(Brand.accent.opacity(0.7))
                    Text(state.history.isEmpty ? L("Aucune dictée pour l'instant", "No dictations yet") : L("Aucun résultat", "No results"))
                        .font(.system(size: 13, weight: .medium))
                    if state.history.isEmpty {
                        HStack(spacing: 5) {
                            Text(L("Appuie sur", "Press")).foregroundStyle(.secondary)
                            KeyCap(text: state.shortcut.displayLabel)
                            Text("et parle.").foregroundStyle(.secondary)
                        }
                        .font(.system(size: 12))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 50)
            }

            LazyVStack(alignment: .leading, spacing: 10, pinnedViews: []) {
                ForEach(groups, id: \.day) { group in
                    SectionLabel(text: dayTitle(group.day))
                        .padding(.top, 8).padding(.leading, 2)
                    ForEach(group.entries) { entry in
                        HistoryRow(entry: entry)
                    }
                }
            }
        }
        .confirmationDialog(L("Effacer tout l'historique ?", "Clear all history?"), isPresented: $confirmClear) {
            Button(L("Tout effacer", "Clear all"), role: .destructive) { state.history.removeAll() }
        } message: {
            Text(L("Les \(state.history.count) dictées seront supprimées de cet ordinateur. Cette action est définitive.", "All \(state.history.count) dictations will be deleted from this computer. This can't be undone."))
        }
    }

    private func dayTitle(_ day: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return L("Aujourd'hui", "Today") }
        if calendar.isDateInYesterday(day) { return L("Hier", "Yesterday") }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
    }
}

struct HistoryRow: View {
    @EnvironmentObject private var state: AppState
    let entry: HistoryEntry
    @State private var hovering = false
    @State private var showRaw = false

    var body: some View {
        Card(padding: 16) {
            HStack(spacing: 8) {
                Text(entry.date.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                    .foregroundStyle(.secondary)
                if let app = entry.appName {
                    HStack(spacing: 3) {
                        Image(systemName: "arrow.turn.down.right").font(.system(size: 9, weight: .semibold))
                        Text(app)
                    }
                    .font(.system(size: 11.5)).foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 2) {
                    Button { state.copyToClipboard(entry.final) } label: { Image(systemName: "doc.on.doc") }
                        .buttonStyle(.ghostIcon).help(L("Copier", "Copy"))
                    Button { state.deleteHistory(entry) } label: { Image(systemName: "trash") }
                        .buttonStyle(.ghostDestructive).help(L("Supprimer", "Delete"))
                }
                .opacity(hovering ? 1 : 0.35)
            }
            Text(entry.final)
                .font(.system(size: 13.5))
                .lineSpacing(2.5)
                .textSelection(.enabled)
                .lineLimit(showRaw ? nil : 4)
            if entry.raw != entry.final {
                Button {
                    withAnimation(.easeOut(duration: 0.18)) { showRaw.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold))
                            .rotationEffect(.degrees(showRaw ? 90 : 0))
                        Text(L("Transcription brute", "Raw transcript"))
                    }
                    .font(.system(size: 11.5, weight: .medium)).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                if showRaw {
                    Text(entry.raw)
                        .font(.system(size: 12.5)).foregroundStyle(.secondary).textSelection(.enabled)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Brand.inset))
                }
            }
        }
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.12), value: hovering)
    }
}

// MARK: - Settings

struct SettingsPane: View {
    @EnvironmentObject private var state: AppState
    @AppStorage(Pref.autoPaste) private var autoPaste = true
    @AppStorage(Pref.restoreClipboard) private var restoreClipboard = true
    @AppStorage(Pref.playSounds) private var playSounds = true
    @AppStorage(Pref.language) private var language = SpokenLanguage.frenchAndEnglish
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            PaneHeader(title: L("Réglages", "Settings"))

            SetupCard()

            Card(padding: 20) {
                CardHeader(title: L("Dictée", "Dictation"), icon: "keyboard")
                SettingRow(title: L("Raccourci", "Shortcut"),
                           subtitle: L("Les touches « maintenir » (⌥ droite, fn…) fonctionnent seulement en appui long et demandent l'autorisation Accessibilité.", "“Hold” keys (right ⌥, fn…) only work when held down and require Accessibility permission.")) {
                    HStack(spacing: 8) {
                        Picker("", selection: Binding(get: { state.shortcut }, set: { state.setShortcut($0) })) {
                            ForEach(shortcutOptions) { s in Text(s.displayLabel).tag(s) }
                        }
                        .labelsHidden()
                        .fixedSize()
                        ShortcutRecorder()
                    }
                }
                SettingRow(title: L("Langue parlée", "Spoken language"),
                           subtitle: L("Ta voix est toujours écrite dans la langue où tu parles, jamais traduite.", "Your voice is always written in the language you speak, never translated.")) {
                    Picker("", selection: $language) {
                        Text(L("Français et anglais", "English and French")).tag(SpokenLanguage.frenchAndEnglish)
                        Text(L("Détection automatique (toutes langues)", "Automatic detection (all languages)")).tag(SpokenLanguage.automatic)
                        Divider()
                        ForEach(SpokenLanguage.all, id: \.code) { lang in
                            Text(lang.name).tag(lang.code)
                        }
                    }
                    .labelsHidden()
                    .fixedSize()
                }
            }

            MicrophoneCard()

            Card(padding: 20) {
                CardHeader(title: L("Comportement", "Behavior"), icon: "slider.horizontal.3")
                VStack(spacing: 8) {
                    ToggleRow(title: L("Coller automatiquement dans l'app active", "Paste automatically into the active app"), isOn: $autoPaste)
                    ToggleRow(title: L("Restaurer le presse-papiers après le collage", "Restore the clipboard after pasting"), isOn: $restoreClipboard)
                        .disabled(!autoPaste)
                        .opacity(autoPaste ? 1 : 0.5)
                    ToggleRow(title: L("Sons de début et de fin", "Start and end sounds"), isOn: $playSounds)
                    ToggleRow(title: L("Lancer Murmure à l'ouverture de session", "Open Murmure at login"), isOn: $launchAtLogin)
                        .onChange(of: launchAtLogin) { _, on in
                            do {
                                if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                                loginError = nil
                            } catch {
                                loginError = L("Impossible : place Murmure dans le dossier Applications d'abord.", "Not possible: move Murmure to the Applications folder first.")
                            }
                        }
                    if let loginError {
                        Text(loginError).font(.system(size: 11.5)).foregroundStyle(Brand.danger)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }

            Card(padding: 20) {
                CardHeader(title: L("Données", "Data"),
                           subtitle: L("Historique et modèles sont stockés uniquement sur cet ordinateur.", "History and models are stored only on this computer."),
                           icon: "externaldrive") {
                    Button(L("Ouvrir le dossier", "Open folder")) { NSWorkspace.shared.open(AppPaths.support) }
                        .buttonStyle(.secondary)
                }
            }

            HStack(spacing: 6) {
                BrandMark(size: 14)
                Text("Murmure \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev")")
            }
            .font(.system(size: 11)).foregroundStyle(.tertiary)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
    }

    private var shortcutOptions: [Shortcut] {
        Shortcut.presets.contains(state.shortcut) ? Shortcut.presets : Shortcut.presets + [state.shortcut]
    }
}

// MARK: - Setup

/// "Pour bien démarrer" checklist, shown at the top of the settings.
struct SetupCard: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var transcriber: Transcriber

    private var modelReady: Bool { transcriber.isReady }
    private var doneCount: Int { [state.micGranted, state.axGranted, modelReady].filter { $0 }.count }
    private var allSet: Bool { doneCount == 3 }

    var body: some View {
        Card(padding: 20) {
            CardHeader(title: L("Pour bien démarrer", "Getting started"),
                       subtitle: allSet ? nil : L("\(doneCount) sur 3 étapes terminées", "\(doneCount) of 3 steps done"),
                       icon: allSet ? "checkmark.seal.fill" : "flag.checkered") {
                if allSet { Tag(text: L("Prêt", "Ready"), tint: Brand.success, icon: "checkmark") }
            }
            if !allSet {
                BrandProgress(value: Double(doneCount) / 3)
            }
            VStack(spacing: 4) {
                SetupRow(done: state.micGranted, icon: "mic.fill", title: L("Micro", "Microphone"),
                         detail: L("Pour entendre ta voix.", "To hear your voice."), action: L("Autoriser", "Allow")) {
                    Task {
                        if await AudioRecorder.requestPermission() { state.micGranted = true }
                        else { Permissions.openMicrophoneSettings() }
                    }
                }
                SetupRow(done: state.axGranted, icon: "hand.raised.fill", title: L("Accessibilité", "Accessibility"),
                         detail: state.axGranted
                            ? L("Pour coller le texte directement dans l'app active.", "To paste the text straight into the active app.")
                            : L("Pour coller le texte tout seul. Si Murmure est déjà coché dans la liste, sélectionne-le, retire-le avec « − », puis rajoute-le.", "To paste the text for you. If Murmure is already checked in the list, select it, remove it with “−”, then add it again."),
                         action: L("Ouvrir les réglages", "Open Settings")) {
                    Permissions.requestAccessibility()
                    Permissions.openAccessibilitySettings()
                }
                SetupRow(done: modelReady, icon: "waveform", title: L("Modèle vocal", "Voice model"),
                         detail: modelDetail, action: L("Choisir", "Choose")) {
                    state.section = .model
                }
            }
        }
        .onChange(of: allSet, initial: true) { _, done in
            if done { UserDefaults.standard.set(true, forKey: Pref.onboarded) }
        }
    }

    private var modelDetail: String {
        switch transcriber.state {
        case .downloading: return L("Téléchargement… \(Int(transcriber.progress * 100)) %", "Downloading… \(Int(transcriber.progress * 100))%")
        case .loading: return L("Préparation (1 à 3 min la première fois)…", "Preparing (1 to 3 min the first time)…")
        case .failed(let e): return L("Erreur : \(e)", "Error: \(e)")
        case .ready: return transcriber.loadedModel.map { transcriber.displayName($0) } ?? L("Prêt", "Ready")
        default: return L("Whisper tourne en local sur ta puce Apple.", "Whisper runs locally on your Apple chip.")
        }
    }
}

struct SetupRow: View {
    let done: Bool
    let icon: String
    let title: String
    let detail: String
    let action: String
    let perform: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(done ? Brand.success.opacity(0.14) : Brand.accent.opacity(0.12))
                    .frame(width: 30, height: 30)
                Image(systemName: done ? "checkmark" : icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(done ? Brand.success : Brand.accent)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .medium))
                Text(detail).font(.system(size: 11.5)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            if !done { Button(action, action: perform).buttonStyle(.primary) }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Microphone

/// Live microphone test for the settings: level meter + verdict.
@MainActor
final class MicTester: ObservableObject {
    @Published private(set) var level: Float = 0      // 0…1, smoothed
    @Published private(set) var peak: Float = 0       // highest level since start
    @Published private(set) var running = false
    @Published private(set) var error: String?

    private let recorder = AudioRecorder()
    private var autoStop: Task<Void, Never>?

    func toggle(deviceUID: String) {
        running ? stop() : start(deviceUID: deviceUID)
    }

    func start(deviceUID: String) {
        stop()
        error = nil
        peak = 0
        recorder.setGain(1)
        recorder.onLevel = { rms in
            let value = min(1, rms.squareRoot() * 2.2)
            Task { @MainActor [weak self] in
                guard let self, self.running else { return }
                self.level = max(value, self.level * 0.75)
                self.peak = max(self.peak, value)
            }
        }
        Task {
            guard await AudioRecorder.requestPermission() else {
                error = L("Accès au micro refusé.", "Microphone access denied.")
                return
            }
            do {
                // Opening a USB mic can take seconds: keep the UI responsive.
                let recorder = self.recorder
                try await Task.detached { try recorder.start(preferredUID: deviceUID) }.value
                running = true
                autoStop = Task {
                    try? await Task.sleep(nanoseconds: 20_000_000_000)
                    if !Task.isCancelled { stop() }
                }
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func stop() {
        autoStop?.cancel()
        if running { _ = recorder.stop() }
        running = false
        level = 0
    }

    var verdict: (String, Color) {
        if !running && peak == 0 { return ("", .secondary) }
        switch peak {
        case ..<0.12: return (L("Rien n'est capté : essaie un autre micro.", "Nothing is picked up: try another microphone."), Brand.danger)
        case ..<0.35: return (L("Niveau faible : rapproche-toi ou monte le volume d'entrée.", "Low level: move closer or raise the input volume."), Brand.warning)
        default: return (L("Bon niveau", "Good level"), Brand.success)
        }
    }
}

/// Segmented level meter (green → amber → red).
struct LevelMeter: View {
    let level: Float
    private let segments = 28

    var body: some View {
        HStack(spacing: 2.5) {
            ForEach(0..<segments, id: \.self) { i in
                let threshold = Float(i) / Float(segments)
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(level > threshold ? color(for: threshold) : Color.primary.opacity(0.08))
            }
        }
        .frame(height: 12)
        .animation(.linear(duration: 0.06), value: level)
    }

    private func color(for position: Float) -> Color {
        switch position {
        case ..<0.6: return Brand.success
        case ..<0.85: return Brand.warning
        default: return Brand.danger
        }
    }
}

struct MicrophoneCard: View {
    @AppStorage(Pref.inputDeviceUID) private var deviceUID = ""
    @AppStorage(Pref.keepMicWarm) private var keepWarm = true
    @AppStorage(Pref.autoNormalize) private var autoNormalize = true
    @State private var devices: [AudioInputDevice] = []
    @State private var hardwareVolume: Float?
    @StateObject private var tester = MicTester()

    private var resolvedDevice: AudioInputDevice? { AudioDevices.resolve(preferredUID: deviceUID) }

    var body: some View {
        Card(padding: 20) {
            CardHeader(title: L("Micro", "Microphone"), icon: "mic")

            SettingRow(title: "Source") {
                HStack(spacing: 6) {
                    Picker("", selection: $deviceUID) {
                        Text(L("Automatique", "Automatic")).tag("")
                        ForEach(devices) { device in
                            Text(device.name).tag(device.uid)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: 260)
                    Button { refresh() } label: { Image(systemName: "arrow.clockwise") }
                        .buttonStyle(.ghostIcon).help(L("Actualiser la liste", "Refresh list"))
                }
            }

            // Live test
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Button {
                        tester.toggle(deviceUID: deviceUID)
                    } label: {
                        Label(tester.running ? L("Arrêter", "Stop") : L("Tester le micro", "Test microphone"),
                              systemImage: tester.running ? "stop.fill" : "play.fill")
                    }
                    .buttonStyle(.secondary)
                    LevelMeter(level: tester.level)
                }
                Group {
                    if let error = tester.error {
                        Text(error).foregroundStyle(Brand.danger)
                    } else if tester.running && tester.peak < 0.12 {
                        Text(L("Parle normalement…", "Speak normally…")).foregroundStyle(.secondary)
                    } else if !tester.verdict.0.isEmpty {
                        Label(tester.verdict.0, systemImage: tester.verdict.1 == Brand.success ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                            .foregroundStyle(tester.verdict.1)
                    }
                }
                .font(.system(size: 12))
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Brand.inset))

            RowDivider()
            SectionLabel(text: "Volume")

            VStack(spacing: 8) {
                if let volume = hardwareVolume, let device = resolvedDevice {
                    SettingRow(title: L("Volume d'entrée", "Input volume")) {
                        sliderControl(value: Binding(get: { Double(volume) }, set: { value in
                            hardwareVolume = Float(value)
                            AudioDevices.setInputVolume(device.id, Float(value))
                        }), range: 0...1, step: nil, label: "\(Int(volume * 100)) %")
                    }
                } else {
                    Text(L("Ce micro ne permet pas de régler son volume matériel. La normalisation automatique s'en charge.", "This microphone has no adjustable hardware volume. Automatic normalization takes care of it."))
                        .font(.system(size: 11.5)).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                ToggleRow(title: L("Normalisation automatique", "Automatic normalization"),
                          subtitle: L("Remet chaque dictée à un bon niveau.", "Brings every dictation to a good level."), isOn: $autoNormalize)
                ToggleRow(title: L("Micro toujours prêt", "Always-ready microphone"),
                          subtitle: L("Démarrage instantané, sans couper le début de ta phrase.", "Instant start, without cutting the beginning of your sentence."), isOn: $keepWarm)
            }
        }
        .onAppear { refresh() }
        .onDisappear { tester.stop() }
        .onChange(of: deviceUID) { _, uid in
            refresh()
            if tester.running { tester.start(deviceUID: uid) }
        }
    }

    private func sliderControl(value: Binding<Double>, range: ClosedRange<Double>, step: Double?, label: String) -> some View {
        HStack(spacing: 10) {
            if let step {
                Slider(value: value, in: range, step: step)
            } else {
                Slider(value: value, in: range)
            }
            Text(label)
                .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .controlSize(.small)
        .frame(width: 260)
    }

    private func refresh() {
        devices = AudioDevices.inputs()
        hardwareVolume = resolvedDevice.flatMap { AudioDevices.inputVolume($0.id) }
    }
}

// MARK: - Shortcut recorder

struct ShortcutRecorder: View {
    @EnvironmentObject private var state: AppState
    @State private var recording = false
    @State private var monitor: Any?

    private static let functionKeys: Set<UInt16> = [122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111]

    var body: some View {
        Button(recording ? L("Tape ta combinaison…", "Type your shortcut…") : L("Personnaliser…", "Customize…")) {
            recording ? stop() : start()
        }
        .buttonStyle(.secondary)
        .help(recording ? L("Échap pour annuler", "Esc to cancel") : L("Enregistrer un raccourci personnalisé", "Record a custom shortcut"))
        .onDisappear { stop() }
    }

    private func start() {
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == 53 { stop(); return nil }
            let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            guard !flags.isEmpty || Self.functionKeys.contains(event.keyCode) else {
                NSSound.beep()
                return nil
            }
            let shortcut = Shortcut(
                keyCode: UInt32(event.keyCode),
                carbonModifiers: HotkeyManager.carbonModifiers(from: flags),
                label: HotkeyManager.label(keyCode: event.keyCode, flags: flags,
                                           characters: event.charactersIgnoringModifiers))
            state.setShortcut(shortcut)
            stop()
            return nil
        }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        recording = false
    }
}
