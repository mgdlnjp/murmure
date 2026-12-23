import AVFoundation
import CoreMedia

enum RecorderError: LocalizedError {
    case noInput
    case cannotAttach(String)

    var errorDescription: String? {
        switch self {
        case .noInput: return L("Aucun micro disponible.", "No microphone available.")
        case .cannotAttach(let name): return L("Impossible d'utiliser le micro « \(name) ».", "Can't use the microphone “\(name)”.")
        }
    }
}

/// Records from a chosen input device with AVCaptureSession (works with
/// input-only devices such as webcams) and delivers 16 kHz mono Float32.
///
/// "Warm" mode keeps the session running between dictations and keeps a short
/// pre-roll buffer, so recording starts instantly (USB mics can take seconds
/// to wake up) and the very first syllable is not lost.
final class AudioRecorder: NSObject, AVCaptureAudioDataOutputSampleBufferDelegate {
    static let sampleRate: Double = 16_000
    /// Audio kept from just before the shortcut is pressed.
    static let preRollSeconds: Double = 0.5

    private var session: AVCaptureSession?
    private var sessionDeviceUID: String?
    private let queue = DispatchQueue(label: "murmure.audio-capture")
    private let lock = NSLock()

    // Guarded by `lock`.
    private var samples: [Float] = []
    private var preRoll: [Float] = []
    private var capturing = false
    private var gain: Float = 1
    /// Time of the last audio buffer received (0 = none yet since the session opened).
    private var lastBufferAt: TimeInterval = 0
    /// When the current session was started.
    private var sessionStartedAt: TimeInterval = 0
    private var sessionObservers: [NSObjectProtocol] = []

    /// A warm session that has delivered nothing for this long is considered dead
    /// (typical after the Mac sleeps or a USB mic reconnects) and is rebuilt.
    static let staleAfter: TimeInterval = 1.0

    /// Name of the device currently opened.
    private(set) var deviceName: String?

    /// Called on the capture queue with the RMS level of each chunk (after gain).
    var onLevel: ((Float) -> Void)?

    static func requestPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .audio)
        default: return false
        }
    }

    static var isAuthorized: Bool { AVCaptureDevice.authorizationStatus(for: .audio) == .authorized }

    var isWarm: Bool { session?.isRunning == true }

    func setGain(_ value: Float) {
        lock.lock(); gain = max(0.1, value); lock.unlock()
    }

    /// Opens the device without recording (fills the pre-roll only).
    /// - Parameter force: rebuild the session even if it looks alive (after the Mac wakes up).
    func warmUp(preferredUID: String, force: Bool = false) throws {
        if force { closeSession() }
        try openSession(preferredUID: preferredUID)
    }

    /// Closes the device (unless a recording is in progress).
    func coolDown() {
        lock.lock(); let busy = capturing; lock.unlock()
        guard !busy else { return }
        closeSession()
    }

    /// Starts recording. Instant if the session is already warm on the right device.
    func start(preferredUID: String = "") throws {
        try openSession(preferredUID: preferredUID)
        lock.lock()
        samples = preRoll
        capturing = true
        lock.unlock()
    }

    /// Stops recording and returns everything captured (pre-roll included).
    /// - Parameter keepWarm: leave the device open for the next dictation.
    func stop(keepWarm: Bool = false) -> [Float] {
        lock.lock()
        capturing = false
        let result = samples
        samples = []
        lock.unlock()
        if !keepWarm { closeSession() }
        return result
    }

    // MARK: Session

    /// Serialises open/close: warm-up runs in the background, start() on the main thread.
    private let control = NSRecursiveLock()

    private func openSession(preferredUID: String) throws {
        control.lock(); defer { control.unlock() }
        let resolved = AudioDevices.resolve(preferredUID: preferredUID)
        // Already running on the right device and still delivering audio: nothing to do.
        if let session, session.isRunning, sessionDeviceUID == resolved?.uid, isDelivering { return }
        closeSession()

        // CoreAudio UIDs and AVCaptureDevice unique IDs are the same on macOS.
        guard let device = resolved.flatMap({ AVCaptureDevice(uniqueID: $0.uid) })
                ?? AVCaptureDevice.default(for: .audio) else { throw RecorderError.noInput }

        let session = AVCaptureSession()
        session.beginConfiguration()
        guard let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) else {
            throw RecorderError.cannotAttach(device.localizedName)
        }
        session.addInput(input)

        let output = AVCaptureAudioDataOutput()
        output.audioSettings = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: Self.sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsNonInterleaved: false,
            AVLinearPCMIsBigEndianKey: false,
        ]
        output.setSampleBufferDelegate(self, queue: queue)
        guard session.canAddOutput(output) else { throw RecorderError.cannotAttach(device.localizedName) }
        session.addOutput(output)
        session.commitConfiguration()

        lock.lock()
        preRoll = []
        lastBufferAt = 0
        sessionStartedAt = ProcessInfo.processInfo.systemUptime
        lock.unlock()
        self.session = session
        sessionDeviceUID = device.uniqueID
        deviceName = device.localizedName
        observe(session)
        session.startRunning()
    }

    /// True while buffers keep arriving (or the session has only just started).
    private var isDelivering: Bool {
        lock.lock(); defer { lock.unlock() }
        let now = ProcessInfo.processInfo.systemUptime
        if lastBufferAt > 0 { return now - lastBufferAt < Self.staleAfter }
        return now - sessionStartedAt < 3   // a USB mic can take a few seconds to wake up
    }

    /// A session that errors out or gets interrupted is dropped: the next start() reopens it.
    private func observe(_ session: AVCaptureSession) {
        let center = NotificationCenter.default
        let drop: (Notification) -> Void = { [weak self, weak session] _ in
            guard let self, let session else { return }
            self.control.lock(); defer { self.control.unlock() }
            guard self.session === session else { return }
            self.lock.lock(); let busy = self.capturing; self.lock.unlock()
            if busy {
                // Recording in progress: try to restart the same session in place.
                session.startRunning()
            } else {
                self.closeSession()
            }
        }
        sessionObservers = [
            center.addObserver(forName: AVCaptureSession.runtimeErrorNotification, object: session, queue: nil, using: drop),
            center.addObserver(forName: AVCaptureSession.wasInterruptedNotification, object: session, queue: nil, using: drop),
        ]
    }

    private func closeSession() {
        control.lock(); defer { control.unlock() }
        sessionObservers.forEach(NotificationCenter.default.removeObserver)
        sessionObservers = []
        session?.stopRunning()
        session = nil
        sessionDeviceUID = nil
        queue.sync {}   // drain buffers still being delivered
        lock.lock(); preRoll = []; lock.unlock()
    }

    // MARK: AVCaptureAudioDataOutputSampleBufferDelegate

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let block = CMSampleBufferGetDataBuffer(sampleBuffer),
              let format = CMSampleBufferGetFormatDescription(sampleBuffer),
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee else { return }

        let length = CMBlockBufferGetDataLength(block)
        guard length > 0 else { return }
        var bytes = [UInt8](repeating: 0, count: length)
        guard CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: length, destination: &bytes) == kCMBlockBufferNoErr
        else { return }

        var chunk = decode(bytes, asbd: asbd)
        if abs(asbd.mSampleRate - Self.sampleRate) > 1, asbd.mSampleRate > 0 {
            chunk = Self.resample(chunk, from: asbd.mSampleRate, to: Self.sampleRate)
        }
        guard !chunk.isEmpty else { return }

        lock.lock()
        lastBufferAt = ProcessInfo.processInfo.systemUptime
        let g = gain
        if g != 1 {
            for i in chunk.indices { chunk[i] = Self.softClip(chunk[i] * g) }
        }
        if capturing {
            samples.append(contentsOf: chunk)
        } else {
            preRoll.append(contentsOf: chunk)
            let maxCount = Int(Self.sampleRate * Self.preRollSeconds)
            if preRoll.count > maxCount { preRoll.removeFirst(preRoll.count - maxCount) }
        }
        let isCapturing = capturing
        lock.unlock()

        guard isCapturing || onLevelWhenIdle else { return }
        var sum: Float = 0
        for s in chunk { sum += s * s }
        onLevel?((sum / Float(chunk.count)).squareRoot())
    }

    /// Report levels even when only warm (used by the mic tester).
    var onLevelWhenIdle = false

    // MARK: DSP helpers

    /// Smooth limiter so amplified audio never hard-clips.
    static func softClip(_ x: Float) -> Float {
        if abs(x) < 0.8 { return x }
        return x > 0 ? 0.8 + 0.2 * tanh((x - 0.8) / 0.2) : -0.8 - 0.2 * tanh((-x - 0.8) / 0.2)
    }

    /// Scales a whole recording so its loud parts reach ~0.9 (max ×20).
    static func normalize(_ input: [Float]) -> [Float] {
        guard !input.isEmpty else { return input }
        // Use the 99.9th percentile instead of the absolute peak so one click doesn't block it.
        let magnitudes = input.map(abs).sorted()
        let reference = magnitudes[min(magnitudes.count - 1, Int(Double(magnitudes.count) * 0.999))]
        guard reference > 0.001 else { return input }
        let factor = min(20, 0.9 / reference)
        guard factor > 1.05 else { return input }
        return input.map { softClip($0 * factor) }
    }

    /// Converts the delivered PCM (normally Float32 mono, but be defensive) to mono Float.
    private func decode(_ bytes: [UInt8], asbd: AudioStreamBasicDescription) -> [Float] {
        let channels = max(1, Int(asbd.mChannelsPerFrame))
        let isFloat = asbd.mFormatFlags & kAudioFormatFlagIsFloat != 0
        let bits = Int(asbd.mBitsPerChannel)

        var interleaved: [Float]
        if isFloat, bits == 32 {
            interleaved = bytes.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
        } else if bits == 16 {
            interleaved = bytes.withUnsafeBytes { $0.bindMemory(to: Int16.self).map { Float($0) / 32768 } }
        } else if bits == 32 {
            interleaved = bytes.withUnsafeBytes { $0.bindMemory(to: Int32.self).map { Float($0) / 2_147_483_648 } }
        } else {
            return []
        }
        guard channels > 1 else { return interleaved }
        let frames = interleaved.count / channels
        return (0..<frames).map { frame in
            var total: Float = 0
            for c in 0..<channels { total += interleaved[frame * channels + c] }
            return total / Float(channels)
        }
    }

    /// Linear resampling, only used if the capture output ignored the requested rate.
    static func resample(_ input: [Float], from: Double, to: Double) -> [Float] {
        guard input.count > 1 else { return input }
        let ratio = from / to
        let outCount = Int(Double(input.count) / ratio)
        return (0..<outCount).map { i in
            let pos = Double(i) * ratio
            let idx = Int(pos)
            let frac = Float(pos - Double(idx))
            let a = input[min(idx, input.count - 1)]
            let b = input[min(idx + 1, input.count - 1)]
            return a + (b - a) * frac
        }
    }
}
