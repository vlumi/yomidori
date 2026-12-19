import SwiftUI
import YomidoriCore

/// What kind of words the cards hold, by JLPT level, N5 first: at each level a bar of its
/// cards in their ranks' colors, the most grown birds first and the waiting and shelved
/// last, and how many are started. The bars are drawn against the level's whole list, or
/// against the cards, the level with the most filling its row, as the switch in the
/// header says. The words on no list follow as numbers. Numbers to see by, not a goal:
/// no list is official.
struct JLPTSection: View {
    let coverage: JLPTCoverage
    /// The bars against the cards, not the lists.
    @Binding var amongCards: Bool

    var body: some View {
        Section {
            ForEach(JLPTCoverage.levels, id: \.self) { level in
                if let listed = coverage.listed[level] {
                    row(level, listed: listed)
                }
            }
            LabeledContent {
                count(nil)
            } label: {
                Text("On no JLPT list", bundle: .module)
            }
            .accessibilityElement(children: .combine)
        } header: {
            HStack {
                Text("JLPT levels", bundle: .module)
                Spacer()
                Picker(selection: $amongCards) {
                    Text("Of the list", bundle: .module).tag(false)
                    Text("Of your cards", bundle: .module).tag(true)
                } label: {
                    Text("Scale", bundle: .module)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .controlSize(.mini)
                .fixedSize()
            }
        } footer: {
            Text(
                // swiftlint:disable:next line_length
                "Each level's cards in their ranks' colors, the most grown first, waiting and shelved in gray. The levels are Jonathan Waller's estimate; the test publishes no lists.",
                bundle: .module)
        }
    }

    private func row(_ level: Int, listed: Int) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: "N\(level)")
                .font(.body.weight(.semibold))
                .frame(minWidth: 32, alignment: .leading)
            RankStackBar(
                counts: coverage.ranks(at: level),
                whole: amongCards ? coverage.largestLevel : listed
            )
            .accessibilityHidden(true)
            // In a column as wide as the longest count could be, so the bars line up.
            ZStack(alignment: .trailing) {
                widest.hidden()
                count(level, listed: listed)
            }
            .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }

    /// Against the list, the cards of the list's words; against the cards, the started of
    /// the cards.
    @ViewBuilder private func count(_ level: Int?, listed: Int? = nil) -> some View {
        let cards = coverage.count(at: level).formatted()
        let started = coverage.started(at: level).formatted()
        Group {
            if !amongCards, let listed {
                Text(verbatim: "\(cards) / \(listed.formatted())")
            } else {
                Text("\(started) of \(cards) started", bundle: .module)
            }
        }
        .font(.subheadline.monospacedDigit())
        .foregroundStyle(.secondary)
        .lineLimit(1)
    }

    /// The widest a count could be in the mode shown, holding the column's width.
    private var widest: some View {
        let most = coverage.listed.values.max() ?? 0
        let cards = max(coverage.largestLevel, coverage.count(at: nil))
        return Group {
            if amongCards {
                Text("\(cards.formatted()) of \(cards.formatted()) started", bundle: .module)
            } else {
                Text(verbatim: "\(most.formatted()) / \(most.formatted())")
            }
        }
        .font(.subheadline.monospacedDigit())
        .lineLimit(1)
    }
}

/// A thin bar of cards by rank against a whole: the most grown birds first, then the
/// hatchlings, the eggs waiting and the shelved, over a faint track for the rest.
struct RankStackBar: View {
    let counts: [Rank: Int]
    let whole: Int

    /// The order along the bar: flying high first, shelved last.
    private static let order: [Rank] = Rank.allCases.sorted { $0 > $1 }

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                ForEach(Self.order, id: \.self) { rank in
                    if let count = counts[rank], count > 0, whole > 0 {
                        rank.color.frame(
                            width: geometry.size.width * min(CGFloat(count) / CGFloat(whole), 1))
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .frame(height: 8)
        .background(Color.secondary.opacity(0.08))
        .clipShape(Capsule())
    }
}
