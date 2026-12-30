import Foundation
import SwiftUI
import YomidoriCore

#if os(iOS)
@preconcurrency import AVFoundation
import AVKit
import UIKit
#endif

/// A frame grab, not a photo capture: nothing is written to the library and there is no
/// shutter sound (mandatory for photo capture in Japan). Off iOS there is no camera.
/// Sendable by confinement: the session and the device are only touched on `queue`, the
/// published state only on the main thread; the compiler cannot see through the queue.
final class Camera: ObservableObject, @unchecked Sendable {
    enum Access {
        case undetermined
        case ready
        case denied
        case unavailable
        /// Taken by a call or another app for the moment; back when that ends.
        case interrupted
    }

    @Published private(set) var access: Access = .undetermined
    /// Whether the camera has a light to shine on the page; known once it is set up.
    @Published private(set) var hasTorch = false
    /// Whether the light is wanted: on while the camera runs, out with it, and on again
    /// at the next start, so page after page in a dark room keeps its light.
    @Published private(set) var torchOn = false

    #if os(iOS)
    let session = AVCaptureSession()
    private let output = AVCaptureVideoDataOutput()
    private let frames = FrameSink()
    private let queue = DispatchQueue(label: "fi.misaki.yomidori.camera")
    private var configured = false
    private var device: AVCaptureDevice?
    private var rotation: AVCaptureDevice.RotationCoordinator?
    private var rotationObservation: NSKeyValueObservation?
    /// The layer the coordinator was made for; a retake shows a new one.
    private weak var rotatedLayer: AVCaptureVideoPreviewLayer?
    private var zoomRange: ClosedRange<CGFloat> = 1...1
    private var zoomAtPinchStart: CGFloat = 1
    /// Whether the camera should run, set at once by start and stop; the queue checks it, so a
    /// stop that overtakes a start still waiting on the permission leaves the camera off.
    private let wanted = NSLock()
    private nonisolated(unsafe) var wantsRunning = false
    /// `torchOn` for the queue, under the same lock.
    private nonisolated(unsafe) var wantsTorch = false
    /// Whether this camera began the device's orientation notifications; main thread only.
    private var generatingOrientation = false
    #endif

    /// On the main thread, as `stop`: the orientation notifications are the device's.
    @MainActor func start() {
        #if os(iOS)
        wanted.withLock { wantsRunning = true }
        // For `takeStill` to know a flat phone from one held up; ended in `stop`, once for
        // each beginning — the count is the device's, shared with HeldOrientation.
        if !generatingOrientation {
            generatingOrientation = true
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        }
        AVCaptureDevice.requestAccess(for: .video) { [self] granted in
            guard granted else { return set(.denied) }
            queue.async { [self] in
                guard wanted.withLock({ wantsRunning }) else { return }
                // Configured once it has been, so a camera that was not there is asked
                // for again at the next start, not taken as there.
                if !configured {
                    guard configure() else { return set(.unavailable) }
                    configured = true
                    capExposure()
                }
                session.startRunning()
                set(session.isRunning ? .ready : .unavailable)
                applyTorch()
            }
        }
        #else
        access = .unavailable
        #endif
    }

    /// The light's switch, for the button; nil where the camera has no light.
    @MainActor var switchTorch: (@MainActor () -> Void)? {
        guard hasTorch else { return nil }
        return { [self] in setTorch(!torchOn) }
    }

    @MainActor func setTorch(_ on: Bool) {
        torchOn = on
        #if os(iOS)
        wanted.withLock { wantsTorch = on }
        queue.async { [self] in applyTorch() }
        #endif
    }

    /// A frame still waited for is answered with nothing, not left to arrive at the next start.
    @MainActor func stop() {
        #if os(iOS)
        wanted.withLock { wantsRunning = false }
        if generatingOrientation {
            generatingOrientation = false
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
        queue.async { [self] in
            frames.cancel()
            session.stopRunning()
        }
        #endif
    }

    #if os(iOS)
    /// The screen gone with the camera running: the session is let go of with it.
    deinit {
        let session = session
        let frames = frames
        queue.async {
            frames.cancel()
            if session.isRunning { session.stopRunning() }
        }
    }
    #endif

    /// The frame comes as the output delivers it, upright for a phone held upright, and is
    /// turned after the way the phone is held: on a phone, whose screen is locked upright, as
    /// the icons stood when the button was pressed, which is what the reader saw, and on an
    /// iPad, whose screen turns, as the preview stood. The camera's own reading of gravity
    /// is not asked: on a train, braking and curves lean it away from what the icons show,
    /// and the still came out sideways under an upright screen. Turning the output itself
    /// between shots makes the camera rebuild its pipeline, and the frame after that is
    /// dark, and may come from another of its cameras.
    @MainActor
    func takeStill() async -> Still? {
        #if os(iOS)
        let frames = frames
        let turn: CGFloat
        if OrientationLock.isLocked {
            // The icons turn one way to stand upright; the frame turns the other.
            turn = -HeldOrientation.shared.iconTurn.degrees
        } else {
            turn =
                (rotation?.videoRotationAngleForHorizonLevelPreview ?? Self.outputAngle)
                - Self.outputAngle
        }
        let queue = queue
        return await withCheckedContinuation { continuation in
            queue.async {
                let ticket = frames.request(continuation, turn: turn)
                // A frame that never comes — the session interrupted or stopped under the
                // request — must not leave the shutter waiting forever.
                queue.asyncAfter(deadline: .now() + Self.longestWait) {
                    frames.cancel(ticket: ticket)
                }
            }
        }
        #else
        return nil
        #endif
    }

    /// `scale` is relative to where the pinch began.
    func pinch(scale: CGFloat, began: Bool) {
        #if os(iOS)
        queue.async { [self] in
            guard let device, (try? device.lockForConfiguration()) != nil else { return }
            defer { device.unlockForConfiguration() }
            if began { zoomAtPinchStart = device.videoZoomFactor }
            device.videoZoomFactor = min(
                max(zoomAtPinchStart * scale, zoomRange.lowerBound), zoomRange.upperBound)
        }
        #endif
    }

    #if os(iOS)
    /// The preview follows the screen's orientation; the coordinator says by how much to turn
    /// it, and a still. Called once the layer shows.
    @MainActor func attach(_ layer: AVCaptureVideoPreviewLayer) {
        guard rotatedLayer !== layer, let device else { return }
        // Made again for each layer, as a retake shows a new one: the preview angle is worked
        // out for the layer the coordinator was given.
        let coordinator = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: layer)
        rotation = coordinator
        rotatedLayer = layer
        let target = WeakLayer(layer)
        rotationObservation = coordinator.observe(
            \.videoRotationAngleForHorizonLevelPreview, options: [.initial, .new]
        ) { coordinator, _ in
            target.layer?.connection?.videoRotationAngle =
                coordinator.videoRotationAngleForHorizonLevelPreview
        }
    }

    /// The layer the coordinator turns, held weakly for its observation. Sendable by
    /// confinement: the coordinator reports on the main thread, where the layer lives.
    private final class WeakLayer: @unchecked Sendable {
        weak var layer: AVCaptureVideoPreviewLayer?

        init(_ layer: AVCaptureVideoPreviewLayer) {
            self.layer = layer
        }
    }
    #endif

    /// `point` in the device's own coordinates, as the preview layer converts a tap.
    func focus(at point: CGPoint) {
        #if os(iOS)
        queue.async { [self] in
            guard let device, device.isFocusPointOfInterestSupported,
                (try? device.lockForConfiguration()) != nil
            else { return }
            defer { device.unlockForConfiguration() }
            device.focusPointOfInterest = point
            device.focusMode = .autoFocus
            if device.isExposurePointOfInterestSupported {
                device.exposurePointOfInterest = point
                device.exposureMode = .autoExpose
            }
            device.isSubjectAreaChangeMonitoringEnabled = true
        }
        #endif
    }

    private func set(_ access: Access) {
        DispatchQueue.main.async { self.access = access }
    }

    #if os(iOS)
    /// The output's turn, set once: a phone held upright.
    private static let outputAngle: CGFloat = 90
    /// How long a shutter press waits for a frame.
    private static let longestWait: TimeInterval = 4
    /// The longest exposure the camera may choose; past it, it turns the gain up instead.
    private static let longestExposure = CMTime(value: 1, timescale: 60)

    /// In low light the camera lengthens the exposure, and a hand's tremor blurs the page
    /// across it; capped, the frame comes out grainier but sharp, and text reads through
    /// grain far better than through blur. Set once the session's format is settled.
    private func capExposure() {
        guard let device, (try? device.lockForConfiguration()) != nil else { return }
        defer { device.unlockForConfiguration() }
        let format = device.activeFormat
        device.activeMaxExposureDuration = CMTimeClampToRange(
            Self.longestExposure,
            range: CMTimeRange(start: format.minExposureDuration, end: format.maxExposureDuration))
    }

    /// The light as wanted, on the queue: lit only while the session runs, as its stop puts
    /// it out, and a light too hot to use is left off.
    private func applyTorch() {
        guard let device, device.hasTorch, session.isRunning,
            (try? device.lockForConfiguration()) != nil
        else { return }
        defer { device.unlockForConfiguration() }
        if wanted.withLock({ wantsTorch }), device.isTorchAvailable {
            try? device.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
        } else if device.torchMode != .off {
            device.torchMode = .off
        }
    }

    /// One virtual device where the phone has several, so a close page goes to the ultra-wide
    /// (macro) and a pinch past the wide's reach to the telephoto, both optical.
    private func configure() -> Bool {
        let kinds: [AVCaptureDevice.DeviceType] = [
            .builtInTripleCamera, .builtInDualWideCamera, .builtInWideAngleCamera,
        ]
        guard
            let device = kinds.lazy
                .compactMap({ AVCaptureDevice.default($0, for: .video, position: .back) }).first,
            let input = try? AVCaptureDeviceInput(device: device)
        else { return false }
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .photo
        // The sensor's own planar format, a byte and a half a pixel: the frames stream the
        // whole time the camera is up and only one is ever kept, so they are not converted
        // to four-byte BGRA at frame rate; the one taken is converted on its own.
        output.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String:
                kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        ]
        output.alwaysDiscardsLateVideoFrames = true
        // With the photo preset the output delivers preview-sized frames by default,
        // about a megapixel; the still wants the sensor's full frame.
        output.automaticallyConfiguresOutputBufferDimensions = false
        output.deliversPreviewSizedOutputBuffers = false
        output.setSampleBufferDelegate(frames, queue: queue)
        guard session.canAddInput(input), session.canAddOutput(output) else { return false }
        session.addInput(input)
        session.addOutput(output)
        output.connection(with: .video)?.videoRotationAngle = Self.outputAngle
        self.device = device
        focusNear(device)
        let hasTorch = device.hasTorch
        DispatchQueue.main.async { self.hasTorch = hasTorch }
        NotificationCenter.default.addObserver(
            self, selector: #selector(subjectAreaChanged),
            name: AVCaptureDevice.subjectAreaDidChangeNotification,
            object: device)
        // A call, or another app's camera: the frames stop, and so must a shutter waiting
        // for one; the preview says so, and comes back when the camera does.
        NotificationCenter.default.addObserver(
            self, selector: #selector(interrupted),
            name: AVCaptureSession.wasInterruptedNotification,
            object: session)
        NotificationCenter.default.addObserver(
            self, selector: #selector(interruptionEnded),
            name: AVCaptureSession.interruptionEndedNotification, object: session)
        NotificationCenter.default.addObserver(
            self, selector: #selector(runtimeError),
            name: AVCaptureSession.runtimeErrorNotification,
            object: session)
        return true
    }

    @objc private func interrupted() {
        queue.async { [self] in frames.cancel() }
        set(.interrupted)
    }

    @objc private func interruptionEnded() {
        set(.ready)
    }

    /// The session fell over (a media services reset, say): started again if still wanted.
    @objc private func runtimeError() {
        queue.async { [self] in
            frames.cancel()
            guard wanted.withLock({ wantsRunning }) else { return }
            session.startRunning()
            set(session.isRunning ? .ready : .unavailable)
        }
    }

    /// The page moved after a tap to focus: back to following it.
    @objc private func subjectAreaChanged() {
        queue.async { [self] in
            guard let device, (try? device.lockForConfiguration()) != nil else { return }
            defer { device.unlockForConfiguration() }
            device.isSubjectAreaChangeMonitoringEnabled = false
            if device.isFocusModeSupported(.continuousAutoFocus) {
                device.focusMode = .continuousAutoFocus
            }
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
        }
    }

    /// On a virtual device zoom 1 is the ultra-wide, so start at the wide camera's own framing;
    /// keep the autofocus in the near range.
    private func focusNear(_ device: AVCaptureDevice) {
        guard (try? device.lockForConfiguration()) != nil else { return }
        defer { device.unlockForConfiguration() }
        let switchOver =
            device.virtualDeviceSwitchOverVideoZoomFactors.first.map { CGFloat(truncating: $0) }
            ?? 1
        // Kept inside what the device allows now; a virtual device may allow less.
        let lowest = device.minAvailableVideoZoomFactor
        let highest = max(lowest, device.maxAvailableVideoZoomFactor)
        let wide = min(max(switchOver, lowest), highest)
        zoomRange = wide...max(wide, min(wide * 5, highest))
        device.videoZoomFactor = wide
        if device.isFocusModeSupported(.continuousAutoFocus) {
            device.focusMode = .continuousAutoFocus
        }
        if device.isAutoFocusRangeRestrictionSupported {
            device.autoFocusRangeRestriction = .near
        }
    }
    #endif
}
