import AppKit
import ApplicationServices
import Carbon.HIToolbox

// MARK: - Global hotkey

/// Global shortcut handling.
/// - Regular shortcuts (⌥Space…) use Carbon `RegisterEventHotKey`, which needs no permission
///   and reports both press and release.
/// - Modifier-only shortcuts (right ⌥, fn…) use NSEvent flagsChanged monitors (needs Accessibility).
final class HotkeyManager {
    static let shared = HotkeyManager()

    var onPress: (() -> Void)?
    var onRelease: (() -> Void)?
    var onEscape: (() -> Void)?
    /// A non-shortcut key was typed while a modifier-only shortcut was held.
    var onInterrupted: (() -> Void)?

    private var handlerRef: EventHandlerRef?
    private var mainRef: EventHotKeyRef?
    private var escapeRef: EventHotKeyRef?
    private var monitors: [Any] = []
    private var current: Shortcut?
    private var modifierDown = false

    private let signature: OSType = 0x4D524D52 // "MRMR"

    private init() {}

    func install() {
        guard handlerRef == nil else { return }
        var types = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)),
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased)),
        ]
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
            guard let event else { return noErr }
            var hotKeyID = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
            let pressed = GetEventKind(event) == UInt32(kEventHotKeyPressed)
            let id = hotKeyID.id
            DispatchQueue.main.async { HotkeyManager.shared.handleCarbon(id: id, pressed: pressed) }
            return noErr
        }, types.count, &types, nil, &handlerRef)
    }

    func register(_ shortcut: Shortcut) {
        unregisterMain()
        current = shortcut
        if shortcut.modifierOnly {
            installModifierMonitors(for: shortcut)
        } else {
            RegisterEventHotKey(shortcut.keyCode, shortcut.carbonModifiers,
                                EventHotKeyID(signature: signature, id: 1),
                                GetApplicationEventTarget(), 0, &mainRef)
        }
    }

    /// Esc is only grabbed while recording / processing, so it keeps working elsewhere.
    func setEscapeEnabled(_ enabled: Bool) {
        if enabled, escapeRef == nil {
            RegisterEventHotKey(UInt32(kVK_Escape), 0, EventHotKeyID(signature: signature, id: 2),
                                GetApplicationEventTarget(), 0, &escapeRef)
        } else if !enabled, let ref = escapeRef {
            UnregisterEventHotKey(ref)
            escapeRef = nil
        }
    }

    private func unregisterMain() {
        if let ref = mainRef { UnregisterEventHotKey(ref); mainRef = nil }
        monitors.forEach { NSEvent.removeMonitor($0) }
        monitors.removeAll()
        modifierDown = false
    }

    private func handleCarbon(id: UInt32, pressed: Bool) {
        switch (id, pressed) {
        case (1, true): onPress?()
        case (1, false): onRelease?()
        case (2, true): onEscape?()
        default: break
        }
    }

    private func installModifierMonitors(for shortcut: Shortcut) {
        let flag: NSEvent.ModifierFlags
        switch shortcut.keyCode {
        case 54, 55: flag = .command
        case 58, 61: flag = .option
        case 59, 62: flag = .control
        case 63: flag = .function
        default: flag = .option
        }
        let keyCode = UInt16(shortcut.keyCode)

        let handleFlags: (NSEvent) -> Void = { [weak self] event in
            guard let self, event.keyCode == keyCode else { return }
            let down = event.modifierFlags.contains(flag)
            if down, !self.modifierDown {
                self.modifierDown = true
                self.onPress?()
            } else if !down, self.modifierDown {
                self.modifierDown = false
                self.onRelease?()
            }
        }
        let handleKey: (NSEvent) -> Void = { [weak self] _ in
            guard let self, self.modifierDown else { return }
            self.modifierDown = false
            self.onInterrupted?()
        }

        if let m = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged, handler: handleFlags) { monitors.append(m) }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .keyDown, handler: handleKey) { monitors.append(m) }
        if let m = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged, handler: { handleFlags($0); return $0 }) {
            monitors.append(m)
        }
    }

    // MARK: Recording a custom shortcut

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var m: UInt32 = 0
        if flags.contains(.command) { m |= UInt32(cmdKey) }
        if flags.contains(.shift) { m |= UInt32(shiftKey) }
        if flags.contains(.option) { m |= UInt32(optionKey) }
        if flags.contains(.control) { m |= UInt32(controlKey) }
        return m
    }

    static func label(keyCode: UInt16, flags: NSEvent.ModifierFlags, characters: String?) -> String {
        var s = ""
        if flags.contains(.control) { s += "⌃" }
        if flags.contains(.option) { s += "⌥" }
        if flags.contains(.shift) { s += "⇧" }
        if flags.contains(.command) { s += "⌘" }
        let names: [UInt16: String] = [
            49: L("Espace", "Space"), 36: "↩", 48: "⇥", 51: "⌫", 53: L("Échap", "Esc"),
            122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
            98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12",
            123: "←", 124: "→", 125: "↓", 126: "↑",
        ]
        let key = names[keyCode] ?? (characters ?? "?").uppercased()
        return s.isEmpty ? key : "\(s) \(key)"
    }
}

// MARK: - Paste

enum Paster {
    /// Puts `text` on the pasteboard and sends ⌘V to the frontmost app.
    /// Optionally restores the previous pasteboard content afterwards.
    static func paste(_ text: String, autoPaste: Bool, restoreClipboard: Bool) {
        let pb = NSPasteboard.general
        let saved: [[NSPasteboard.PasteboardType: Data]] = (pb.pasteboardItems ?? []).map { item in
            var dict: [NSPasteboard.PasteboardType: Data] = [:]
            for type in item.types {
                if let data = item.data(forType: type) { dict[type] = data }
            }
            return dict
        }

        pb.clearContents()
        pb.setString(text, forType: .string)

        guard autoPaste, Permissions.accessibilityGranted else { return }
        sendCommandV()

        guard restoreClipboard, !saved.isEmpty else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            pb.clearContents()
            let items = saved.map { dict -> NSPasteboardItem in
                let item = NSPasteboardItem()
                for (type, data) in dict { item.setData(data, forType: type) }
                return item
            }
            pb.writeObjects(items)
        }
    }

    private static func sendCommandV() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let vKey = CGKeyCode(kVK_ANSI_V)
        let down = CGEvent(keyboardEventSource: source, virtualKey: vKey, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: vKey, keyDown: false)
        down?.flags = .maskCommand
        up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }
}

// MARK: - Context

enum ContextReader {
    static func frontmostAppName() -> String? {
        NSWorkspace.shared.frontmostApplication?.localizedName
    }

    /// Selected text in the focused field of the frontmost app (Accessibility API).
    static func selectedText() -> String? {
        guard Permissions.accessibilityGranted else { return nil }
        let system = AXUIElementCreateSystemWide()
        var focused: CFTypeRef?
        guard AXUIElementCopyAttributeValue(system, kAXFocusedUIElementAttribute as CFString, &focused) == .success,
              let focused, CFGetTypeID(focused) == AXUIElementGetTypeID() else { return nil }
        let element = focused as! AXUIElement
        var selected: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXSelectedTextAttribute as CFString, &selected) == .success,
              let text = selected as? String, !text.isEmpty else { return nil }
        return text
    }

    static func clipboardText() -> String? {
        NSPasteboard.general.string(forType: .string)
    }
}

// MARK: - Permissions

enum Permissions {
    static var accessibilityGranted: Bool { AXIsProcessTrusted() }

    static func requestAccessibility() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    static func openAccessibilitySettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }

    static func openMicrophoneSettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")
    }

    private static func open(_ string: String) {
        if let url = URL(string: string) { NSWorkspace.shared.open(url) }
    }
}

// MARK: - Sounds

enum Sounds {
    static func play(_ name: String) {
        guard UserDefaults.standard.bool(forKey: Pref.playSounds) else { return }
        NSSound(named: NSSound.Name(name))?.play()
    }
    static func start() { play("Tink") }
    static func stop() { play("Pop") }
    static func error() { play("Basso") }
}
