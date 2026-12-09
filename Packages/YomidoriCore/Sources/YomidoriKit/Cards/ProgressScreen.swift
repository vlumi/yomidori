import Charts
import SwiftUI
import YomidoriCore

/// The reviewing done: today and all time in numbers, the days studied over the last year,
/// the longest streaks and the records, and then over a chosen span the answers right and
/// wrong, the ranks as they stood, the time spent, and the words started. A finger on a
/// chart shows that period's numbers above it.
struct ProgressScreen: View {
    @AppStorage(SettingsKey.showStreaks) private var showStreaks = true
    /// The Time chart's bars per period, or its line added up.
    @AppStorage(SettingsKey.studyTimeCumulative) private var timeAddedUp = false
    @State private var span: ProgressSpan = .fourWeeks
    @State private var question: Question?
    @State private var today: DayTally?
    @State private var buckets: [DayTally] = []
    @State private var snapshots: [RankSnapshot] = []
    @State private var streak = 0
    @State private var total = Progress.Total()
    @State private var started = 0
    @State private var streaks: [Streak] = []
    @State private var history: [DayTally] = []
    @State private var records = ProgressRecords()
    /// Whether the filters' row has started under the bar: once it has, a copy floats there,
    /// where the row stood, until it comes back. The row reports the flip alone, not where
    /// it stands on every scroll frame, which would rebuild the whole screen each frame.
    @State private var filtersUnderBar = false
    /// Where the bar ends, in the list's own terms.
    @State private var barBottom: CGFloat = 0

    /// The floating copy's margin above the filters, so it takes over the row in place.
    private static let floatMargin: CGFloat = 8

    var body: some View {
        List {
            if total.answered == 0 && snapshots.count < 2 {
                Text("Nothing reviewed yet. Do a lesson, then a review.", bundle: .module)
                    .foregroundStyle(.secondary)
            } else {
                stats
                // The whole history first: the year's days, the streaks and the records
                // take no span or question.
                Section {
                    StudyCalendar(
                        days: history, now: Date(), calendar: Calendar.autoupdatingCurrent)
                } header: {
                    Text("Days studied", bundle: .module)
                }
                if showStreaks, !streaks.isEmpty {
                    StreaksSection(streaks: streaks, now: Date())
                }
                if !records.isEmpty {
                    RecordsSection(records: records, calendar: Calendar.autoupdatingCurrent)
                }
                // The span and the question shape the charts below alone, so they stand
                // right above them; scrolled past, they float at the top.
                Section {
                    filters
                        .onGeometryChange(for: Bool.self) {
                            $0.frame(in: .scrollView).minY < barBottom + Self.floatMargin
                        } action: {
                            filtersUnderBar = $0
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    AnswersChart(buckets: buckets, unit: span.unit, question: question)
                } header: {
                    Text("Reviews", bundle: .module)
                }
                if snapshots.count >= 2 {
                    Section {
                        RankHistoryChart(snapshots: snapshots, unit: span.unit, question: question)
                    } header: {
                        Text("Ranks", bundle: .module)
                    } footer: {
                        if question != nil, snapshots.filter(\.hasQuestions).count < 2 {
                            Text(
                                // swiftlint:disable:next line_length
                                "The ranks of each question are kept apart from now on; the chart fills in over the days.",
                                bundle: .module)
                        }
                    }
                }
                Section {
                    StudyTimeChart(
                        buckets: buckets, unit: span.unit, question: question,
                        cumulative: timeAddedUp)
                } header: {
                    // The chart's switch in its header, as Coming up's; under the title
                    // where the row is too narrow for both.
                    FitsOrStacks(spacing: 8, trailingLast: true) {
                        Text("Time", bundle: .module)
                            .fixedSize()
                        StudyTimeShape(cumulative: $timeAddedUp, unit: span.unit)
                    }
                    .textCase(nil)
                }
                Section {
                    StartedChart(buckets: buckets, unit: span.unit)
                } header: {
                    Text("Words started", bundle: .module)
                }
            }
        }
        .navigationTitle(Text("Progress", bundle: .module))
        // The bar's bottom in the list's own terms: the list scrolls under the bar, and its
        // top inset is where the bar ends, a large title's or an inline one's.
        .onScrollGeometryChange(for: CGFloat.self) {
            $0.contentInsets.top
        } action: { _, inset in
            barBottom = inset
        }
        // The filters again, floating under the bar once their row starts under it; an
        // overlay, not an inset, so the list doesn't jump when they appear.
        .overlay(alignment: .top) {
            if filtersUnderBar {
                filters
                    .padding(.horizontal, 16)
                    .padding(.vertical, Self.floatMargin)
                    .background(.bar)
            }
        }
        .onAppear(perform: reload)
        .onChange(of: span) { reload() }
        .onReceive(Cards.changes(of: [.card])) { _ in reload() }
        // The first day of the week, and the calendar, are the system's; a change in
        // Settings redraws the weeks and the records here without a restart.
        .onReceive(
            NotificationCenter.default.publisher(for: NSLocale.currentLocaleDidChangeNotification)
        ) { _ in reload() }
    }

    private var filters: some View {
        VStack(spacing: 8) {
            Picker(selection: $span) {
                ForEach(ProgressSpan.allCases) { span in span.title.tag(span) }
            } label: {
                Text("Span", bundle: .module)
            }
            .pickerStyle(.segmented)
            QuestionPicker(question: $question)
        }
    }

    private var stats: some View {
        Group {
            Section {
                StatRow(stats: todayStats)
            } header: {
                Text("Today", bundle: .module)
            }
            Section {
                StatRow(stats: [
                    Stat(
                        value: total.answered.formatted(), label: Text("Reviews", bundle: .module)),
                    Stat(
                        value: Percent.text(total.accuracy), label: Text("Correct", bundle: .module)
                    ),
                    Stat(value: Self.hours(total.seconds), label: Text("Hours", bundle: .module)),
                    Stat(value: started.formatted(), label: Text("Words started", bundle: .module)),
                ])
            } header: {
                Text("All time", bundle: .module)
            }
        }
    }

    private var todayStats: [Stat] {
        var stats = [
            Stat(value: (today?.total ?? 0).formatted(), label: Text("Reviews", bundle: .module)),
            Stat(value: Percent.text(today?.accuracy), label: Text("Correct", bundle: .module)),
            Stat(
                value: ((today?.seconds ?? 0) / 60).formatted(),
                label: Text("Minutes", bundle: .module)),
        ]
        if showStreaks {
            stats.append(
                Stat(value: streak.formatted(), label: Text("Days in a row", bundle: .module)))
        }
        return stats
    }

    private func reload() {
        let cards = Cards.store?.cards() ?? []
        let calendar = Calendar.autoupdatingCurrent
        let now = Date()
        today = Progress.tallies(of: cards, from: now, to: now, calendar: calendar).first
        streak = Progress.streak(of: cards, at: now, calendar: calendar)
        total = Progress.total(of: cards)
        started = cards.filter { $0.started != nil }.count
        streaks = Array(Records.streaks(of: cards, calendar: calendar).prefix(5))
        let all = RankHistory.replay(cards, through: now, calendar: calendar)
        let earliest = [Progress.earliest(of: cards), all.first?.day].compactMap { $0 }.min()
        history = Progress.tallies(of: cards, from: earliest ?? now, to: now, calendar: calendar)
        records = ProgressRecords.of(days: history, calendar: calendar)
        let start = span.start(now: now, earliest: earliest, calendar: calendar)
        buckets = Progress.rollUp(
            Progress.tallies(of: cards, from: start, to: now, calendar: calendar),
            by: span.unit, calendar: calendar)
        snapshots = RankSnapshot.thinned(
            all.filter { $0.day >= start }, by: span.unit, calendar: calendar)
    }

    private static func hours(_ seconds: Int) -> String {
        let hours = Double(seconds) / 3600
        return hours < 10 ? String(format: "%.1f", hours) : Int(hours.rounded()).formatted()
    }
}

enum Percent {
    static func text(_ fraction: Double?) -> String {
        fraction.map { "\(Int(($0 * 100).rounded()))%" } ?? "–"
    }
}

extension ProgressSpan {
    var title: Text {
        switch self {
        case .fourWeeks: return Text("4 weeks", bundle: .module)
        case .threeMonths: return Text("3 months", bundle: .module)
        case .year: return Text("Year", bundle: .module)
        case .all: return Text("All", bundle: .module)
        }
    }
}

private struct Stat {
    let value: String
    let label: Text
}

/// Four numbers side by side, each over its name.
private struct StatRow: View {
    let stats: [Stat]

    var body: some View {
        HStack(alignment: .top) {
            ForEach(Array(stats.enumerated()), id: \.offset) { _, stat in
                VStack(spacing: 2) {
                    Text(verbatim: stat.value)
                        .font(.title2.weight(.semibold))
                        .monospacedDigit()
                    stat.label
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 4)
    }
}

/// All the questions or one of them, for the charts to follow: the reading's, the meaning's
/// and the pitch's ranks climb apart.
struct QuestionPicker: View {
    @Binding var question: Question?

    var body: some View {
        Picker(selection: $question) {
            Text("All", bundle: .module).tag(Question?.none)
            ForEach(Question.allCases, id: \.self) { question in
                Text(verbatim: question.name).tag(Question?.some(question))
            }
        } label: {
            Text("Question", bundle: .module)
        }
        .pickerStyle(.segmented)
    }
}

extension Question {
    /// The question's name, for a picker or a legend.
    var name: String {
        switch self {
        case .reading: return String(localized: "Reading", bundle: .module)
        case .meaning: return String(localized: "Meaning", bundle: .module)
        case .pitch: return String(localized: "Pitch", bundle: .module)
        }
    }

    /// Violet for the reading, rose for the meaning, amber for the pitch: the same wherever
    /// a question is told from the others, the review's tag, a legend, a chart's bars.
    var color: Color {
        switch self {
        case .reading: return Palette.reading
        case .meaning: return Palette.meaning
        case .pitch: return Palette.pitch
        }
    }

    /// The question's symbol, beside its name on the review's tag and alone on its mark.
    var symbol: String {
        switch self {
        case .reading: return "character.ja"
        case .meaning: return "text.book.closed"
        case .pitch: return "waveform"
        }
    }
}
