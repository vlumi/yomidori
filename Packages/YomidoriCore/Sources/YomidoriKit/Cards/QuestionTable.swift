import SwiftUI
import YomidoriCore

/// A card's questions as a table, one row each under one row of headings, so the values read
/// down a column: the question's rank, its right and wrong answers, the day it is next asked,
/// and the rank above with the right answers on time it takes and the day of the last.
struct QuestionTable: View {
    let card: Card
    @AppStorage(SettingsKey.retention) private var retention = FSRS.desiredRetention

    var body: some View {
        let now = Date()
        let questions = Question.allCases.filter {
            card.state(for: $0) != nil && ($0 != .reading || card.asksReading)
        }
        if !questions.isEmpty {
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                GridRow {
                    Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                    heading(Text("Rank", bundle: .module))
                    heading(Image(systemName: "checkmark"))
                        .accessibilityLabel(Text("Good", bundle: .module))
                    heading(Image(systemName: "xmark"))
                        .accessibilityLabel(Text("Again", bundle: .module))
                    heading(Text("Due", bundle: .module))
                    heading(Text("Next rank", bundle: .module))
                }
                ForEach(questions, id: \.self) { question in
                    row(question, next: card.nextRank(for: question, at: now, retention: retention))
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func row(_ question: Question, next: NextRank?) -> some View {
        let rank = card.rank(for: question)
        let good = card.answers(to: question, graded: .good)
        let again = card.answers(to: question, graded: .again)
        let due = card.state(for: question)?.due
        return GridRow(alignment: .firstTextBaseline) {
            // The question by its mark alone, as in the legends: the names crowd a phone.
            QuestionMark(question: question, size: 20)
            RankMark(rank: rank, size: 20)
                .gridColumnAlignment(.center)
            number(good)
            number(again)
            Group {
                if let due { Self.day(due) } else { Text(verbatim: "–") }
            }
            .monospacedDigit()
            if let next {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    RankMark(rank: next.rank, size: 16)
                        .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: "×\(next.answers)")
                            .monospacedDigit()
                        Self.day(next.date)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                // Its own width, not the heading's: the day is wider than the count over it.
                .fixedSize()
            } else {
                Text(verbatim: "–").foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label(question, rank: rank, good: good, again: again, next: next))
    }

    private func heading(_ content: some View) -> some View {
        content
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    private func number(_ value: Int) -> some View {
        Text(verbatim: value.formatted())
            .monospacedDigit()
            .gridColumnAlignment(.trailing)
    }

    /// A day as short as it reads: now, today, tomorrow, else the month and day, with the
    /// year only when it is most of a year away.
    static func day(_ date: Date, now: Date = Date()) -> Text {
        Text(verbatim: dayString(date, now: now))
    }

    static func dayString(_ date: Date, now: Date = Date()) -> String {
        let calendar = Calendar.autoupdatingCurrent
        if date <= now { return String(localized: "Now", bundle: .module) }
        if calendar.isDateInToday(date) { return String(localized: "Today", bundle: .module) }
        if calendar.isDateInTomorrow(date) {
            return String(localized: "Tomorrow", bundle: .module)
        }
        // Within the next ten months the month and day can't be mistaken; the year beyond.
        if date.timeIntervalSince(now) < 300 * 86_400 {
            return date.formatted(.dateTime.month(.abbreviated).day())
        }
        return date.formatted(.dateTime.year().month(.abbreviated).day())
    }

    /// The row in words, for VoiceOver.
    private func label(
        _ question: Question, rank: Rank, good: Int, again: Int, next: NextRank?
    ) -> String {
        var parts = [
            question.name, RankName.string(for: rank),
            String(localized: "\(good) good · \(again) again", bundle: .module),
        ]
        if let due = card.state(for: question)?.due {
            parts.append(String(localized: "Due \(Self.dayString(due))", bundle: .module))
        }
        if let next {
            let rank = RankName.string(for: next.rank)
            let day = Self.dayString(next.date)
            parts.append(
                String(
                    localized: "\(rank) after \(next.answers) more right answers on time, \(day)",
                    bundle: .module))
        }
        return parts.joined(separator: ", ")
    }
}
