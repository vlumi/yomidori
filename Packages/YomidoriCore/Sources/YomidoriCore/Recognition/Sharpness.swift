import Foundation

/// How sharp a frame is, from its brightness alone: the squared steps between neighbouring
/// pixels, over a grid across the middle of the frame. A blurred frame, shaken by the
/// shutter tap or with the focus still hunting, has soft edges and small steps; a sharp
/// one, the text's strokes against the paper, large ones. Only frames of one moment are
/// compared, so the light and the page are the same and the score needs no scale.
public enum Sharpness {
    /// The grid's points along each side; enough to cross many strokes, few enough to score
    /// a frame in about a millisecond.
    public static let samples = 256

    /// `luma` is one byte a pixel, `rowBytes` apart; the middle half each way is scored.
    public static func score(luma: UnsafeRawBufferPointer, width: Int, height: Int, rowBytes: Int)
        -> Double
    {
        guard width > 2, height > 2, luma.count >= rowBytes * height else { return 0 }
        let left = width / 4
        let top = height / 4
        let right = min(width - 2, left + width / 2)
        let bottom = min(height - 2, top + height / 2)
        let stepX = max(1, (right - left) / samples)
        let stepY = max(1, (bottom - top) / samples)
        var total = 0
        var y = top
        while y <= bottom {
            let row = y * rowBytes
            var x = left
            while x <= right {
                let here = Int(luma[row + x])
                let across = Int(luma[row + x + 1]) - here
                let down = Int(luma[row + rowBytes + x]) - here
                total += across * across + down * down
                x += stepX
            }
            y += stepY
        }
        return Double(total)
    }
}
