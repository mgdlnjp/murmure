import AppKit
import SwiftUI

/// Floating pill shown at the bottom of the screen while dictating.
/// It's a non-activating panel: the app you're typing into keeps focus.
@MainActor
final class HUDController {
    static let shared = HUDController()
    private var panel: NSPanel?
    private let size = NSSize(width: 460, height: 76)

    func setVisible(_ visible: Bool) {
        visible ? show() : hide()
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(contentRect: NSRect(origin: .zero, size: size),
                            styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let host = NSHostingView(rootView: HUDView().environmentObject(AppState.shared))
        host.frame = NSRect(origin: .zero, size: size)
        panel.contentView = host
        return panel
    }

    private func show() {
        let panel = self.panel ?? makePanel()
        self.panel = panel
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        if let frame = screen?.visibleFrame, !panel.isVisible {
            panel.setFrameOrigin(NSPoint(x: frame.midX - size.width / 2, y: frame.minY + 24))
        }
        if !panel.isVisible {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.15
                panel.animator().alphaValue = 1
            }
        } else {
            panel.alphaValue = 1
        }
    }

    private func hide() {
        guard let panel, panel.isVisible else { return }
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.18
            panel.animator().alphaValue = 0
        }, completionHandler: {
            Task { @MainActor in
                if AppState.shared.status == .idle, AppState.shared.notice == nil { panel.orderOut(nil) }
            }
        })
    }
}

struct HUDView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        HStack(spacing: 12) {
            content
        }
        .padding(.leading, 14).padding(.trailing, 9)
        .frame(height: 50)
        .background(
            ZStack {
                VisualEffect(material: .hudWindow, blending: .behindWindow)
                Color.black.opacity(0.55)
            }
            .clipShape(Capsule())
            .overlay(
                Capsule().strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.22), Color.white.opacity(0.05)],
                                   startPoint: .top, endPoint: .bottom))
            )
            .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
        )
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.15), value: state.status)
    }

    @ViewBuilder private var content: some View {
        switch state.status {
        case .recording:
            PulsingDot()
            WaveformBars(levels: state.levels)
            elapsed
            iconButton("checkmark", help: L("Terminer", "Finish")) { state.stopAndProcess() }
            iconButton("xmark", help: L("Annuler (Échap)", "Cancel (Esc)")) { state.cancel() }
        case .transcribing:
            ProgressView().controlSize(.small).tint(Brand.accent)
            Text(L("Transcription…", "Transcribing…"))
                .font(.system(size: 13, weight: .medium))
            iconButton("xmark", help: L("Annuler (Échap)", "Cancel (Esc)")) { state.cancel() }
        case .error(let message):
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Brand.warning)
            Text(message).font(.system(size: 13, weight: .medium)).lineLimit(1)
        case .idle:
            if let notice = state.notice {
                let ok = notice.hasPrefix(L("Copié", "Copied")) || notice.hasPrefix(L("Micro autorisé", "Microphone allowed"))
                Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(ok ? Brand.success : Brand.warning)
                Text(notice).font(.system(size: 13, weight: .medium)).lineLimit(1)
            }
        }
    }

    private var elapsed: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { context in
            let seconds = Int(context.date.timeIntervalSince(state.recordingStart ?? context.date))
            Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                .font(.system(size: 12, weight: .medium).monospacedDigit())
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    private func iconButton(_ symbol: String, help: String, action: @escaping () -> Void) -> some View {
        let primary = symbol == "checkmark"
        return Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .bold))
                .frame(width: 28, height: 28)
                .background(Circle().fill(primary ? AnyShapeStyle(Brand.gradient) : AnyShapeStyle(Color.white.opacity(0.14))))
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

struct WaveformBars: View {
    let levels: [Float]

    var body: some View {
        HStack(alignment: .center, spacing: 2.5) {
            ForEach(levels.indices, id: \.self) { i in
                Capsule()
                    .fill(Color.white)
                    .frame(width: 3, height: 3 + CGFloat(levels[i]) * 24)
            }
        }
        .foregroundStyle(.white)
        .overlay(Brand.voiceGradient.mask(
            HStack(alignment: .center, spacing: 2.5) {
                ForEach(levels.indices, id: \.self) { i in
                    Capsule().frame(width: 3, height: 3 + CGFloat(levels[i]) * 24)
                }
            }))
        .frame(height: 28)
        .animation(.linear(duration: 0.08), value: levels)
    }
}

struct PulsingDot: View {
    @State private var on = false

    var body: some View {
        Circle()
            .fill(Brand.danger)
            .frame(width: 9, height: 9)
            .shadow(color: Brand.danger.opacity(on ? 0.9 : 0), radius: 5)
            .opacity(on ? 1 : 0.45)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) { on = true }
            }
    }
}
