import SwiftUI
import YomidoriCore

/// What kind of words the cards hold, by JLPT level, N5 first and the words on no list
/// last: at each a bar of its cards in their ranks' colors, the most grown birds first and
/// the waiting and shelved last. Against the lists, a level's bar is drawn against its
/// whole list and counts its cards; against the cards, every bar is its own cards' mix and
/// counts the started among them, so a level of a dozen cards reads as well as one of nine
/// hundred. A tap opens a level to its ranks, the way to its cards and the way to the words
/// of its list not kept yet. Numbers to see by, not a goal: no list is official.
struct JLPTSection: View {
    let coverage: JLPTCoverage
    /// The bars against the cards, not the lists.
    @Binding var amongCards: Bool
    /// The levels opened to their ranks.
    @State private var opened: Set<JLPTFilter> = []

    /// The rows, N5 to N1 and then the words on no list.
    private static let rows: [JLPTFilter] = [.n5, .n4, .n3, .n2, .n1, .unlisted]

    var body: some View {
        Section {
            ForEach(Self.rows, id: \.self) { filter in
                if filter == .unlisted || coverage.listed[filter.rawValue] != nil {
                    row(filter)
                    if opened.contains(filter) {
                        details(filter)
                    }
                }
            }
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
            if amongCards {
                Text(
                    // swiftlint:disable:next line_length
                    "Each level's cards in their ranks' colors, the most grown first, waiting and shelved in gray, and how many of them are started. The levels are Jonathan Waller's estimate; the test publishes no lists.",
                    bundle: .module)
            } else {
                Text(
                    // swiftlint:disable:next line_length
                    "Your cards at each level against the level's list, in their ranks' colors, the most grown first, waiting and shelved in gray. The levels are Jonathan Waller's estimate; the test publishes no lists.",
                    bundle: .module)
            }
        }
    }

    /// A level's line: its name, its bar and its count, opening to its ranks on a tap.
    private func row(_ filter: JLPTFilter) -> some View {
        let level = Self.level(of: filter)
        let listed = level.flatMap { coverage.listed[$0] }
        let isOpen = opened.contains(filter)
        return Button {
            withAnimation(.snappy) {
                if isOpen { opened.remove(filter) } else { opened.insert(filter) }
            }
        } label: {
            HStack(spacing: 12) {
                // In a column as wide as the widest name, so the bars line up.
                ZStack(alignment: .leading) {
                    ForEach(Self.rows, id: \.self) { Self.name(of: $0).hidden() }
                    Self.name(of: filter)
                }
                .font(.body.weight(.semibold))
                .fixedSize()
                if amongCards || listed != nil {
                    RankStackBar(
                        counts: coverage.ranks(at: level),
                        whole: amongCards ? coverage.count(at: level) : listed ?? 0)
                } else {
                    Spacer(minLength: 0)
                }
                ZStack(alignment: .trailing) {
                    widest.hidden()
                    count(level, listed: listed)
                }
                .fixedSize()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    /// An opened level: its cards by rank as the ranks' dots and counts, the most grown
    /// first as along the bar, how much of its list is started, and the way to the cards.
    @ViewBuilder private func details(_ filter: JLPTFilter) -> some View {
        let level = Self.level(of: filter)
        let ranks = coverage.ranks(at: level)
        let shown = RankStackBar.order.filter { (ranks[$0] ?? 0) > 0 }
        if !shown.isEmpty {
            // On one line where it fits, else on two.
            ViewThatFits(in: .horizontal) {
                legend(shown, ranks)
                VStack(alignment: .leading, spacing: 8) {
                    legend(Array(shown.prefix(4)), ranks)
                    legend(Array(shown.dropFirst(4)), ranks)
                }
            }
            .padding(.leading, 12)
        }
        if !amongCards, let listed = level.flatMap({ coverage.listed[$0] }), listed > 0 {
            LabeledContent {
                Text(
                    (Double(coverage.started(at: level)) / Double(listed))
                        .formatted(.percent.precision(.fractionLength(0...1)))
                )
                .monospacedDigit()
            } label: {
                Text("Of the list, started", bundle: .module)
            }
            .padding(.leading, 12)
        }
        if coverage.count(at: level) > 0 {
            Button {
                AppCommands.shared.levelAsked = filter
            } label: {
                Label {
                    Text("Show these cards", bundle: .module)
                } icon: {
                    Image(systemName: "rectangle.stack")
                }
            }
            .padding(.leading, 12)
        }
        if let level, coverage.unkept(at: level) > 0 {
            unkept(level)
        }
    }

    /// The way to the words of a level's list with no card yet, with how many there are.
    private func unkept(_ level: Int) -> some View {
        NavigationLink(value: Screen.unkept(level)) {
            LabeledContent {
                Text(verbatim: coverage.unkept(at: level).formatted())
                    .monospacedDigit()
            } label: {
                Label {
                    Text("Not kept yet", bundle: .module)
                } icon: {
                    Image(systemName: "plus.rectangle.on.rectangle")
                }
            }
        }
        .padding(.leading, 12)
    }

    private func legend(_ shown: [Rank], _ ranks: [Rank: Int]) -> some View {
        HStack(spacing: 14) {
            ForEach(shown, id: \.self) { rank in
                let count = (ranks[rank] ?? 0).formatted()
                HStack(spacing: 4) {
                    RankMark(rank: rank, size: 18)
                    Text(verbatim: count)
                        .font(.subheadline.monospacedDigit())
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: "\(RankName.string(for: rank)), \(count)"))
            }
        }
    }

    /// Against the list, the cards of the list's words (the words on no list, just their
    /// cards); against the cards, the started of the cards.
    @ViewBuilder private func count(_ level: Int?, listed: Int?) -> some View {
        let cards = coverage.count(at: level).formatted()
        Group {
            if amongCards {
                Text(verbatim: "\(coverage.started(at: level).formatted()) / \(cards)")
            } else if let listed {
                Text(verbatim: "\(cards) / \(listed.formatted())")
            } else {
                Text(verbatim: cards)
            }
        }
        .font(.subheadline.monospacedDigit())
        .foregroundStyle(.secondary)
        .lineLimit(1)
    }

    /// The widest a count could be in the mode shown, holding the column's width.
    private var widest: some View {
        let most =
            amongCards
            ? Self.rows.map { coverage.count(at: Self.level(of: $0)) }.max() ?? 0
            : coverage.listed.values.max() ?? 0
        return Text(verbatim: "\(most.formatted()) / \(most.formatted())")
            .font(.subheadline.monospacedDigit())
            .lineLimit(1)
    }

    /// The level a row stands for, nil for the words on no list.
    private static func level(of filter: JLPTFilter) -> Int? {
        filter == .unlisted ? nil : filter.rawValue
    }

    private static func name(of filter: JLPTFilter) -> Text {
        filter == .unlisted
            ? Text("Unlisted", bundle: .module)
            : Text(verbatim: "N\(filter.rawValue)")
    }
}

/// A thin bar of cards by rank against a whole: the most grown birds first, then the
/// hatchlings, the eggs waiting and the shelved, over a faint track for the rest.
struct RankStackBar: View {
    let counts: [Rank: Int]
    let whole: Int

    /// The order along the bar: flying high first, shelved last.
    static let order: [Rank] = Rank.allCases.sorted { $0 > $1 }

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
        .accessibilityHidden(true)
    }
}
