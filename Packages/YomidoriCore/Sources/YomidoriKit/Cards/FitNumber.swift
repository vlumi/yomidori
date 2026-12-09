import SwiftUI

/// A number in a stat tile, held to one line: a count that outgrows its column — six digits
/// with their separators in a column of four on a small phone — is scaled down to fit, to
/// seven tenths at the least, instead of breaking across lines. The tile keeps the line
/// height of the full-size font, so a shrunk number's label stays level with its neighbours'.
struct FitNumber: View {
    let value: String
    let font: Font

    init(_ value: String, font: Font) {
        self.value = value
        self.font = font
    }

    var body: some View {
        Text(verbatim: "0")
            .hidden()
            .frame(maxWidth: .infinity)
            .overlay {
                Text(verbatim: value)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(font)
    }
}
