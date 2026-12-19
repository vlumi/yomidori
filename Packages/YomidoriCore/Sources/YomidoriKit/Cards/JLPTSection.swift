import SwiftUI
import YomidoriCore

/// What kind of words the cards hold, by JLPT level: at each level, N5 first, how many of
/// its list's words are on the cards, with a thin bar for the share; then how many are on
/// no list at all. Numbers to see by, not a goal: no list is official.
struct JLPTSection: View {
    let coverage: JLPTCoverage

    var body: some View {
        Section {
            ForEach(JLPTCoverage.levels, id: \.self) { level in
                if let listed = coverage.listed[level] {
                    row(level, kept: coverage.kept[level] ?? 0, listed: listed)
                }
            }
            LabeledContent {
                Text(verbatim: coverage.unlisted.formatted())
                    .monospacedDigit()
            } label: {
                Text("On no JLPT list", bundle: .module)
            }
        } header: {
            Text("JLPT levels", bundle: .module)
        } footer: {
            Text(
                // swiftlint:disable:next line_length
                "How many of each level's words are on the cards. The levels are Jonathan Waller's estimate; the test publishes no lists.",
                bundle: .module)
        }
    }

    /// The longest list's size: no count in the column is wider than it twice over.
    private var widest: Int { coverage.listed.values.max() ?? 0 }

    private static func count(_ kept: Int, of listed: Int) -> String {
        "\(kept.formatted()) / \(listed.formatted())"
    }

    private func row(_ level: Int, kept: Int, listed: Int) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: "N\(level)")
                .font(.body.weight(.semibold))
                .frame(minWidth: 32, alignment: .leading)
            Gauge(value: coverage.share(of: level) ?? 0) {
                EmptyView()
            }
            .gaugeStyle(.linearCapacity)
            .tint(Palette.nightGreen)
            .accessibilityHidden(true)
            // In a column as wide as the longest count could be, so the bars line up.
            ZStack(alignment: .trailing) {
                Text(verbatim: Self.count(widest, of: widest)).hidden()
                Text(verbatim: Self.count(kept, of: listed))
            }
            .font(.subheadline.monospacedDigit())
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}
