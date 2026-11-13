import AppKit
import SwiftUI

// MARK: - Tokens

/// Murmure's visual identity: a warm orange gradient (from the app icon),
/// neutral surfaces and hairline borders.
enum Brand {
    static let accent = Color(red: 0.976, green: 0.451, blue: 0.086)     // #F97316
    static let accentDeep = Color(red: 0.886, green: 0.318, blue: 0.047) // #E2510C
    static let accentWarm = Color(red: 0.984, green: 0.749, blue: 0.141) // #FBBF24
    static let success = Color(red: 0.204, green: 0.741, blue: 0.459)
    static let warning = Color(red: 0.961, green: 0.620, blue: 0.043)
    static let danger = Color(red: 0.937, green: 0.267, blue: 0.267)

    static let gradient = LinearGradient(colors: [accent, accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let voiceGradient = LinearGradient(colors: [accentWarm, accent], startPoint: .leading, endPoint: .trailing)

    /// Window background behind the cards.
    static let canvas = dynamic(light: (0.962, 0.962, 0.972), dark: (0.086, 0.086, 0.098))
    /// Card surface.
    static let surface = dynamic(light: (1, 1, 1), dark: (0.129, 0.129, 0.145))
    /// Inputs, code blocks, inset areas.
    static let inset = dynamic(light: (0.955, 0.955, 0.965), dark: (0.098, 0.098, 0.110))
    static let hairline = Color.primary.opacity(0.08)

    private static func dynamic(light: (Double, Double, Double), dark: (Double, Double, Double)) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let c = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: 1)
        })
    }
}

enum Metrics {
    static let cardRadius: CGFloat = 14
    static let controlRadius: CGFloat = 8
}

// MARK: - Layout

struct PaneHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .tracking(-0.6)
            if let subtitle {
                Text(subtitle).font(.system(size: 13)).foregroundStyle(.secondary)
            }
        }
        .padding(.bottom, 6)
    }
}

/// Elevated surface grouping related content.
struct Card<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous)
                    .fill(Brand.surface)
                    .shadow(color: .black.opacity(0.04), radius: 1, y: 1)
                    .shadow(color: .black.opacity(0.03), radius: 12, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous)
                    .strokeBorder(Brand.hairline)
            )
    }
}

/// Title row at the top of a card.
struct CardHeader<Accessory: View>: View {
    let title: String
    var subtitle: String? = nil
    var icon: String? = nil
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            if let icon { IconBadge(symbol: icon) }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold))
                if let subtitle {
                    Text(subtitle).font(.system(size: 12)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            accessory
        }
    }
}

extension CardHeader where Accessory == EmptyView {
    init(title: String, subtitle: String? = nil, icon: String? = nil) {
        self.init(title: title, subtitle: subtitle, icon: icon) { EmptyView() }
    }
}

/// One setting: label (+ optional help) on the left, control on the right.
struct SettingRow<Control: View>: View {
    let title: String
    var subtitle: String? = nil
    @ViewBuilder var control: Control

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13))
                if let subtitle {
                    Text(subtitle).font(.system(size: 11.5)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 12)
            control
        }
        .frame(minHeight: 28)
    }
}

/// Toggle laid out as a setting row with a compact switch.
struct ToggleRow: View {
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool

    var body: some View {
        SettingRow(title: title, subtitle: subtitle) {
            Toggle("", isOn: $isOn).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
    }
}

struct RowDivider: View {
    var body: some View { Rectangle().fill(Brand.hairline).frame(height: 1) }
}

struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(0.7)
            .foregroundStyle(.secondary)
    }
}

// MARK: - Atoms

/// Rounded square holding an SF Symbol, tinted with the brand colours.
struct IconBadge: View {
    let symbol: String
    var size: CGFloat = 30
    var prominent = false

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(prominent ? AnyShapeStyle(Brand.gradient) : AnyShapeStyle(Brand.accent.opacity(0.12)))
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: symbol)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(prominent ? AnyShapeStyle(Color.white) : AnyShapeStyle(Brand.accent))
            )
    }
}

/// Small pill label.
struct Tag: View {
    let text: String
    var tint: Color = Brand.accent
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let icon { Image(systemName: icon).font(.system(size: 9, weight: .bold)) }
            Text(text).font(.system(size: 10.5, weight: .semibold))
        }
        .padding(.horizontal, 7).padding(.vertical, 3)
        .foregroundStyle(tint)
        .background(Capsule().fill(tint.opacity(0.13)))
    }
}

struct KeyCap: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Brand.inset))
            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color.primary.opacity(0.12)))
            .overlay(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.primary.opacity(0.10)).frame(height: 1.5).padding(.horizontal, 2)
            }
    }
}

/// The Murmure logo: gradient squircle with a soft waveform (same drawing as the app icon).
struct BrandMark: View {
    var size: CGFloat = 28

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
            .fill(Brand.gradient)
            .frame(width: size, height: size)
            .overlay(
                ZStack {
                    if size >= 20 {
                        SoftWave(frequency: 3.6, phase: 2.0, amplitude: 0.243)
                            .stroke(.white.opacity(0.30), style: StrokeStyle(lineWidth: size * 0.024, lineCap: .round))
                        SoftWave(frequency: 2.4, phase: 1.0, amplitude: 0.218)
                            .stroke(.white.opacity(0.50), style: StrokeStyle(lineWidth: size * 0.029, lineCap: .round))
                    }
                    SoftWave(frequency: 3.0, phase: 0, amplitude: 0.31)
                        .stroke(.white, style: StrokeStyle(lineWidth: max(1.3, size * 0.055), lineCap: .round, lineJoin: .round))
                }
                .padding(.horizontal, size * 0.125)
            )
            .shadow(color: Brand.accentDeep.opacity(0.35), radius: size * 0.18, y: size * 0.06)
    }
}

/// A sine wave fading out at both ends (gaussian envelope), like a whisper.
struct SoftWave: Shape {
    let frequency: CGFloat
    let phase: CGFloat
    /// Peak height as a fraction of the logo height.
    let amplitude: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let steps = 120
        // The logo body is square: express amplitude relative to the full mark height.
        let height = rect.height
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let envelope = exp(-pow((t - 0.5) / 0.30, 2))
            // SwiftUI's y axis points down: subtract to match the AppKit icon drawing.
            let y = rect.midY - amplitude * height * envelope * sin(2 * .pi * frequency * t + phase)
            let point = CGPoint(x: rect.minX + rect.width * t, y: y)
            i == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        return path
    }
}

struct StatusDot: View {
    let color: Color
    var body: some View {
        Circle().fill(color).frame(width: 7, height: 7)
            .shadow(color: color.opacity(0.6), radius: 3)
    }
}

/// Thin gradient progress bar.
struct BrandProgress: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.08))
                Capsule().fill(Brand.gradient).frame(width: max(6, geo.size.width * value))
            }
        }
        .frame(height: 5)
        .animation(.easeOut(duration: 0.25), value: value)
    }
}

/// Large number + caption.
struct StatTile: View {
    let value: String
    let label: String
    var icon: String

    var body: some View {
        Card(padding: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(value)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .tracking(-0.5)
                        .contentTransition(.numericText())
                    Text(label).font(.system(size: 12)).foregroundStyle(.secondary)
                        .lineLimit(1).minimumScaleFactor(0.8)
                }
                Spacer()
                Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(Brand.accent)
            }
        }
    }
}

/// Monospaced block with a copy button.
struct CodeBlock: View {
    let code: String
    @State private var copied = false

    var body: some View {
        HStack(alignment: .top) {
            Text(code)
                .font(.system(size: 12, design: .monospaced))
                .lineSpacing(3)
                .textSelection(.enabled)
            Spacer()
            Button {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(code, forType: .string)
                copied = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
            } label: {
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(copied ? Brand.success : .secondary)
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
            .help(L("Copier", "Copy"))
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: Metrics.controlRadius, style: .continuous).fill(Brand.inset))
        .overlay(RoundedRectangle(cornerRadius: Metrics.controlRadius, style: .continuous).strokeBorder(Brand.hairline))
    }
}

/// Search field with a magnifier and a clear button.
struct SearchField: View {
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
            TextField(placeholder, text: $text).textFieldStyle(.plain).font(.system(size: 13))
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 11).padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: Metrics.controlRadius + 1, style: .continuous).fill(Brand.surface))
        .overlay(RoundedRectangle(cornerRadius: Metrics.controlRadius + 1, style: .continuous).strokeBorder(Brand.hairline))
    }
}

// MARK: - Buttons

/// Filled brand-gradient button for the main action of a view.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12.5, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: Metrics.controlRadius - 1, style: .continuous)
                    .fill(Brand.gradient)
                    .overlay(RoundedRectangle(cornerRadius: Metrics.controlRadius - 1, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.18)))
                    .shadow(color: Brand.accentDeep.opacity(configuration.isPressed ? 0.1 : 0.28), radius: 4, y: 2)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Neutral bordered button.
struct SecondaryButtonStyle: ButtonStyle {
    var destructive = false

    func makeBody(configuration: Configuration) -> some View {
        SecondaryButtonBody(configuration: configuration, destructive: destructive)
    }
}

private struct SecondaryButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let destructive: Bool
    @Environment(\.isEnabled) private var isEnabled
    @State private var hovering = false

    var body: some View {
        configuration.label
            .font(.system(size: 12.5, weight: .medium))
            .foregroundStyle(destructive ? AnyShapeStyle(Brand.danger) : AnyShapeStyle(Color.primary))
            .padding(.horizontal, 11).padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: Metrics.controlRadius - 1, style: .continuous)
                    .fill(Color.primary.opacity(configuration.isPressed ? 0.10 : hovering ? 0.07 : 0.045))
            )
            .overlay(RoundedRectangle(cornerRadius: Metrics.controlRadius - 1, style: .continuous)
                .strokeBorder(Brand.hairline))
            .opacity(isEnabled ? 1 : 0.4)
            .onHover { hovering = $0 }
            .animation(.easeOut(duration: 0.12), value: hovering)
    }
}

/// Icon-only button that reveals a background on hover.
struct GhostIconButtonStyle: ButtonStyle {
    var destructive = false

    func makeBody(configuration: Configuration) -> some View {
        GhostIconBody(configuration: configuration, destructive: destructive)
    }
}

private struct GhostIconBody: View {
    let configuration: ButtonStyleConfiguration
    let destructive: Bool
    @State private var hovering = false

    var body: some View {
        configuration.label
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(destructive && hovering ? AnyShapeStyle(Brand.danger) : AnyShapeStyle(Color.secondary))
            .frame(width: 26, height: 26)
            .background(RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color.primary.opacity(configuration.isPressed ? 0.12 : hovering ? 0.07 : 0)))
            .contentShape(Rectangle())
            .onHover { hovering = $0 }
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
    static var destructiveSecondary: SecondaryButtonStyle { SecondaryButtonStyle(destructive: true) }
}

extension ButtonStyle where Self == GhostIconButtonStyle {
    static var ghostIcon: GhostIconButtonStyle { GhostIconButtonStyle() }
    static var ghostDestructive: GhostIconButtonStyle { GhostIconButtonStyle(destructive: true) }
}

// MARK: - AppKit bridges

struct VisualEffect: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .sidebar
    var blending: NSVisualEffectView.BlendingMode = .behindWindow

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blending
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.material = material
        view.blendingMode = blending
    }
}

/// Lets the user drag the window from an area under the transparent title bar.
struct WindowDragArea: NSViewRepresentable {
    final class DragView: NSView {
        override func mouseDown(with event: NSEvent) { window?.performDrag(with: event) }
    }
    func makeNSView(context: Context) -> NSView { DragView() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

// MARK: - Menu bar icon

/// Template images for the menu bar, drawn with the same waveform as the logo.
enum MenuBarIcon {
    static let idle = make(recording: false)
    static let recording = make(recording: true)

    private static func wavePath(in rect: CGRect, amplitude: CGFloat) -> NSBezierPath {
        let path = NSBezierPath()
        let steps = 80
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let envelope = exp(-pow((t - 0.5) / 0.30, 2))
            let y = rect.midY + amplitude * rect.height * envelope * sin(2 * .pi * 3.0 * t)
            let point = NSPoint(x: rect.minX + rect.width * t, y: y)
            i == 0 ? path.move(to: point) : path.line(to: point)
        }
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        return path
    }

    private static func make(recording: Bool) -> NSImage {
        let size = NSSize(width: recording ? 18 : 22, height: 18)
        let image = NSImage(size: size, flipped: false) { bounds in
            NSColor.black.set()
            if recording {
                // Filled disc with the wave cut out of it.
                NSBezierPath(ovalIn: bounds.insetBy(dx: 0.5, dy: 0.5)).fill()
                NSGraphicsContext.current?.compositingOperation = .destinationOut
                let wave = wavePath(in: bounds.insetBy(dx: 3.5, dy: 4), amplitude: 0.42)
                wave.lineWidth = 1.6
                wave.stroke()
            } else {
                let wave = wavePath(in: bounds.insetBy(dx: 1.5, dy: 2), amplitude: 0.44)
                wave.lineWidth = 1.7
                wave.stroke()
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}
