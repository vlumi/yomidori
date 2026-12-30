import AVFoundation
import CoreGraphics
import CoreImage
import Foundation
import YomidoriCore
import os

#if os(iOS)
/// Hands one frame to whoever asked, as a still — upright, with the copy the screen shows —
/// and every other frame is dropped. Not the next frame but the sharpest of the next half
/// second: the tap on the shutter shakes the phone, and in low light, with the exposure
/// long, the frame right after it came out blurred. Touched on the camera queue only, which
/// is what makes it safe to send.
final class FrameSink: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate,
    @unchecked Sendable
{
    private struct Request {
        let ticket: Int
        let continuation: CheckedContinuation<Still?, Never>
        let turn: CGFloat
        /// When the sharpest frame so far is taken.
        let until: ContinuousClock.Instant
        /// The sharpest frame so far, held back from the camera's pool until then.
        var best: (buffer: CVPixelBuffer, score: Double)?
        var seen = 0
    }

    /// How long the frames are watched for the sharpest: past the shake of the tap, and
    /// short enough that the page still freezes at once.
    static let window: Duration = .milliseconds(500)

    private var pending: Request?
    private var tickets = 0

    /// `turn` is how far clockwise the frame is to be turned to stand upright. The ticket
    /// names this request, for a timeout to give up on it and no later one.
    @discardableResult
    func request(_ continuation: CheckedContinuation<Still?, Never>, turn: CGFloat) -> Int {
        pending?.continuation.resume(returning: nil)
        tickets += 1
        pending = Request(
            ticket: tickets, continuation: continuation, turn: turn,
            until: .now + Self.window)
        return tickets
    }

    /// The request still waiting is answered with nothing; with a ticket, only that request.
    func cancel(ticket: Int? = nil) {
        guard let pending, ticket == nil || ticket == pending.ticket else { return }
        pending.continuation.resume(returning: nil)
        self.pending = nil
    }

    func captureOutput(
        _ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard var pending, let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let score = Self.sharpness(of: buffer)
        pending.seen += 1
        if score > pending.best?.score ?? -1 { pending.best = (buffer, score) }
        guard ContinuousClock.now >= pending.until, let best = pending.best else {
            self.pending = pending
            return
        }
        self.pending = nil
        let started = ContinuousClock.now
        let still = Self.still(from: best.buffer, turn: pending.turn)
        Self.log.info(
            "still made in \(ContinuousClock.now - started), the sharpest of \(pending.seen)")
        pending.continuation.resume(returning: still)
    }

    /// The frame's brightness plane scored as it stands, nothing converted or copied.
    private static func sharpness(of buffer: CVPixelBuffer) -> Double {
        guard CVPixelBufferGetPlaneCount(buffer) > 0 else { return 0 }
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddressOfPlane(buffer, 0) else { return 0 }
        let height = CVPixelBufferGetHeightOfPlane(buffer, 0)
        let rowBytes = CVPixelBufferGetBytesPerRowOfPlane(buffer, 0)
        return Sharpness.score(
            luma: UnsafeRawBufferPointer(start: base, count: rowBytes * height),
            width: CVPixelBufferGetWidthOfPlane(buffer, 0), height: height, rowBytes: rowBytes)
    }

    private static let log = Logger(subsystem: "fi.misaki.yomidori", category: "camera")

    /// One context for the one frame taken per page; nothing cached between frames.
    private static let context = CIContext(options: [.cacheIntermediates: false])

    /// The frame as a still of its own, copied out of the buffer, which the camera takes
    /// back for the next frame: converted from the camera's planar format and turned
    /// upright in one pass, and drawn down to the screen's size in another over the same
    /// image — not turned and scaled again as 48-megapixel bitmaps afterwards, which was
    /// seconds of nothing on the screen after the shutter.
    private static func still(from buffer: CVPixelBuffer, turn: CGFloat) -> Still? {
        let frame = CIImage(cvPixelBuffer: buffer).oriented(orientation(turning: turn))
        guard let image = context.createCGImage(frame, from: frame.extent) else { return nil }
        let longest = max(frame.extent.width, frame.extent.height)
        let scale = min(1, CGFloat(Still.previewSide) / longest)
        guard scale < 1 else { return Still(image: image, preview: image) }
        let small = frame.applyingFilter(
            "CILanczosScaleTransform",
            parameters: [kCIInputScaleKey: scale, kCIInputAspectRatioKey: 1])
        guard let preview = context.createCGImage(small, from: small.extent) else { return nil }
        return Still(image: image, preview: preview)
    }

    /// The EXIF orientation that stands for a clockwise turn by `degrees`, rounded to a
    /// quarter.
    private static func orientation(turning degrees: CGFloat) -> CGImagePropertyOrientation {
        switch ((Int((degrees / 90).rounded()) % 4) + 4) % 4 {
        case 1: return .right
        case 2: return .down
        case 3: return .left
        default: return .up
        }
    }
}
#endif
