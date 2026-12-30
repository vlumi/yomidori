import XCTest

@testable import YomidoriCore

final class SharpnessTests: XCTestCase {
    /// Black strokes on white paper, two pixels wide every eight, and the same blurred by a
    /// box of `blur` pixels each way, as a shaken frame smears them.
    private func page(width: Int, height: Int, rowBytes: Int, blur: Int = 0) -> [UInt8] {
        var sharp = [UInt8](repeating: 0, count: rowBytes * height)
        for y in 0..<height {
            for x in 0..<width {
                sharp[y * rowBytes + x] = (x % 8 < 2 || y % 8 < 2) ? 20 : 235
            }
        }
        guard blur > 0 else { return sharp }
        var smeared = sharp
        for y in 0..<height {
            for x in 0..<width {
                var total = 0
                var count = 0
                for dy in -blur...blur {
                    for dx in -blur...blur {
                        let sy = y + dy
                        let sx = x + dx
                        guard (0..<height).contains(sy), (0..<width).contains(sx) else { continue }
                        total += Int(sharp[sy * rowBytes + sx])
                        count += 1
                    }
                }
                smeared[y * rowBytes + x] = UInt8(total / count)
            }
        }
        return smeared
    }

    private func score(_ bytes: [UInt8], width: Int, height: Int, rowBytes: Int) -> Double {
        bytes.withUnsafeBytes {
            Sharpness.score(luma: $0, width: width, height: height, rowBytes: rowBytes)
        }
    }

    func testASharpPageOutscoresTheSameShaken() {
        let sharp = score(
            page(width: 200, height: 160, rowBytes: 208), width: 200, height: 160, rowBytes: 208)
        let shaken = score(
            page(width: 200, height: 160, rowBytes: 208, blur: 2), width: 200, height: 160,
            rowBytes: 208)
        let worse = score(
            page(width: 200, height: 160, rowBytes: 208, blur: 4), width: 200, height: 160,
            rowBytes: 208)
        XCTAssertGreaterThan(sharp, shaken)
        XCTAssertGreaterThan(shaken, worse)
    }

    func testAPlainFrameScoresNothingAndATinyOneIsLeftAlone() {
        let plain = [UInt8](repeating: 128, count: 64 * 64)
        XCTAssertEqual(score(plain, width: 64, height: 64, rowBytes: 64), 0)
        XCTAssertEqual(score([1, 2, 3, 4], width: 2, height: 2, rowBytes: 2), 0)
    }

    func testAShortBufferIsNotRead() {
        let short = [UInt8](repeating: 0, count: 10)
        XCTAssertEqual(score(short, width: 64, height: 64, rowBytes: 64), 0)
    }
}
