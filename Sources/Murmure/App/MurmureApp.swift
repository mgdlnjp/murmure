import AppKit
import SwiftUI

@main
struct MurmureApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var state = AppState.shared

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent()
                .environmentObject(state)
                .environmentObject(state.transcriber)
        } label: {
            switch state.status {
            case .idle: Image(nsImage: MenuBarIcon.idle)
            case .recording: Image(nsImage: MenuBarIcon.recording)
            default: Image(systemName: state.menuBarSymbol)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let state = AppState.shared
        state.bootstrap()

        // Dev only: MURMURE_SNAPSHOT_DIR=/path renders every screen to PNG and quits.
        if let dir = ProcessInfo.processInfo.environment["MURMURE_SNAPSHOT_DIR"] {
            Snapshotter.run(into: URL(fileURLWithPath: dir))
            return
        }

        let variant = UserDefaults.standard.string(forKey: Pref.whisperModel) ?? WhisperModelInfo.recommended
        let ready = state.transcriber.isDownloaded(variant) && state.micGranted && state.axGranted
        if !UserDefaults.standard.bool(forKey: Pref.onboarded) || !ready {
            WindowManager.shared.showMain(section: .settings)
        } else if !launchedAsLoginItem {
            // Opened by the user (Finder, Dock, Spotlight): show the window.
            WindowManager.shared.showMain()
        }
    }

    /// True when macOS started Murmure at login: stay discreet in that case.
    private var launchedAsLoginItem: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == kAEOpenApplication else { return false }
        return event.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        WindowManager.shared.showMain()
        return true
    }
}

/// The main window is managed manually so the app can live in the menu bar
/// and only show a Dock icon while the window is open.
@MainActor
final class WindowManager: NSObject, NSWindowDelegate {
    static let shared = WindowManager()
    private var window: NSWindow?

    func showMain(section: AppSection? = nil) {
        if let section { AppState.shared.section = section }
        if window == nil {
            let root = MainWindow()
                .environmentObject(AppState.shared)
                .environmentObject(AppState.shared.transcriber)
            let window = NSWindow(contentViewController: NSHostingController(rootView: root))
            window.title = "Murmure"
            window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.toolbarStyle = .unified
            window.setContentSize(NSSize(width: 980, height: 680))
            window.minSize = NSSize(width: 780, height: 520)
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            window.setFrameAutosaveName("MurmureMainWindow")
            self.window = window
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

}

// MARK: - Menu bar

struct MenuBarContent: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var transcriber: Transcriber
    @AppStorage(Pref.inputDeviceUID) private var deviceUID = ""
    @State private var devices: [AudioInputDevice] = AudioDevices.inputs()

    var body: some View {
        Button("Murmure…") { WindowManager.shared.showMain() }
            .keyboardShortcut(",")

        Divider()

        Menu(L("Micro : \(currentMicName)", "Microphone: \(currentMicName)")) {
            Toggle(L("Automatique", "Automatic"), isOn: Binding(get: { deviceUID.isEmpty },
                                                set: { if $0 { deviceUID = "" } }))
            Divider()
            ForEach(devices) { device in
                Toggle(device.name, isOn: Binding(get: { deviceUID == device.uid },
                                                  set: { if $0 { deviceUID = device.uid } }))
            }
        }
        .onAppear { devices = AudioDevices.inputs() }

        Button(L("Copier la dernière dictée", "Copy last dictation")) {
            if let last = state.history.first { state.copyToClipboard(last.final) }
        }
        .disabled(state.history.isEmpty)

        dictateButton
            .disabled(!transcriber.isReady || state.isBusy)


        Divider()

        Button(L("Quitter Murmure…", "Quit Murmure…")) { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private var currentMicName: String {
        AudioDevices.resolve(preferredUID: deviceUID)?.name ?? L("aucun", "none")
    }

    private var dictateTitle: String {
        switch state.status {
        case .recording: return L("Terminer la dictée", "Finish dictation")
        case .transcribing: return L("Transcription…", "Transcribing…")
        default: return transcriber.isReady ? L("Dicter", "Dictate") : L("Dicter (modèle vocal non prêt)", "Dictate (voice model not ready)")
        }
    }

    /// Shows the global shortcut next to "Dicter", like ⌘Q next to Quit.
    @ViewBuilder private var dictateButton: some View {
        let button = Button(dictateTitle) { state.toggleFromMenu() }
        if let shortcut = state.shortcut.keyboardShortcut {
            button.keyboardShortcut(shortcut)
        } else {
            // Modifier-only keys (right ⌥, fn…) can't be shown as a menu shortcut.
            Button("\(dictateTitle)   (\(state.shortcut.displayLabel))") { state.toggleFromMenu() }
        }
    }
}

extension Shortcut {
    /// The SwiftUI equivalent, used to display the shortcut in menus.
    var keyboardShortcut: KeyboardShortcut? {
        guard !modifierOnly else { return nil }
        var modifiers: EventModifiers = []
        if carbonModifiers & 0x0100 != 0 { modifiers.insert(.command) }
        if carbonModifiers & 0x0200 != 0 { modifiers.insert(.shift) }
        if carbonModifiers & 0x0800 != 0 { modifiers.insert(.option) }
        if carbonModifiers & 0x1000 != 0 { modifiers.insert(.control) }

        let special: [UInt32: KeyEquivalent] = [
            49: .space, 36: .return, 48: .tab, 51: .delete, 53: .escape,
            123: .leftArrow, 124: .rightArrow, 125: .downArrow, 126: .upArrow,
        ]
        let functionKeys: [UInt32: Int] = [122: 1, 120: 2, 99: 3, 118: 4, 96: 5, 97: 6,
                                           98: 7, 100: 8, 101: 9, 109: 10, 103: 11, 111: 12]
        let key: KeyEquivalent
        if let k = special[keyCode] {
            key = k
        } else if let n = functionKeys[keyCode], let scalar = UnicodeScalar(NSF1FunctionKey + n - 1) {
            key = KeyEquivalent(Character(scalar))
        } else if let last = label.split(separator: " ").last, last.count == 1, let c = last.lowercased().first {
            key = KeyEquivalent(c)
        } else {
            return nil
        }
        return KeyboardShortcut(key, modifiers: modifiers)
    }
}

/// Renders each section of the main window offscreen (light + dark) for design review.
@MainActor
enum Snapshotter {
    static func run(into dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for (name, icon) in [("menubar-idle", MenuBarIcon.idle), ("menubar-recording", MenuBarIcon.recording)] {
            let scale: CGFloat = 6
            let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(icon.size.width * scale),
                                       pixelsHigh: Int(icon.size.height * scale), bitsPerSample: 8,
                                       samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                       colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
            NSColor.white.setFill()
            NSRect(x: 0, y: 0, width: rep.pixelsWide, height: rep.pixelsHigh).fill()
            icon.draw(in: NSRect(x: 0, y: 0, width: rep.pixelsWide, height: rep.pixelsHigh))
            NSGraphicsContext.restoreGraphicsState()
            try? rep.representation(using: .png, properties: [:])?.write(to: dir.appendingPathComponent("\(name).png"))
        }
        let jobs = AppSection.allCases.flatMap { section in
            [(section, NSAppearance.Name.aqua), (section, NSAppearance.Name.darkAqua)]
        }
        render(jobs[...], dir: dir)
    }

    private static func render(_ jobs: ArraySlice<(AppSection, NSAppearance.Name)>, dir: URL) {
        guard let (section, appearanceName) = jobs.first else { NSApp.terminate(nil); return }
        AppState.shared.section = section
        let size = NSSize(width: 980, height: 820)
        let host = NSHostingView(rootView: MainWindow()
            .environmentObject(AppState.shared)
            .environmentObject(AppState.shared.transcriber))
        host.frame = NSRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: appearanceName)
        window.contentView = host
        window.setFrameOrigin(NSPoint(x: -5000, y: -5000))
        window.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            host.layoutSubtreeIfNeeded()
            if let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) {
                host.cacheDisplay(in: host.bounds, to: rep)
                let name = "\(section)-\(appearanceName == .darkAqua ? "dark" : "light").png"
                try? rep.representation(using: .png, properties: [:])?.write(to: dir.appendingPathComponent(name))
            }
            window.orderOut(nil)
            render(jobs.dropFirst(), dir: dir)
        }
    }
}
