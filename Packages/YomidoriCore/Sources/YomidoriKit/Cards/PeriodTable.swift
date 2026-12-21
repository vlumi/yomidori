import SwiftUI
import YomidoriCore

/// One period's row of the table at the top of Progress.
struct PeriodRow {
    let name: Text
    let sum: PeriodSum
    /// A period before one under way, drawn under it smaller and fainter.
    var isPrevious = false
    /// The period before, which the daily averages are compared with.
    var before: PeriodSum?
}

/// Today, this week, this month and all time, a row each under one row of column names, each
/// followed by the period before it where that has anything in it: the reviews, the wrong
/// answers, the time and the words started, so the periods read against each other down a
/// column. As daily averages, the wrong answers give way to the share right, and each
/// number of a period under way is marked up or down against the period before. The week
/// and the month are the calendar's, as the charts' bars are.
struct PeriodTable: View {
    let rows: [PeriodRow]
    /// Daily averages, not totals.
    let perDay: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .bottom, spacing: 8) {
                names(nil, previous: false)
                heading(Text("Reviews", bundle: .module))
                heading(
                    perDay ? Text("Correct", bundle: .module) : Text("Wrong", bundle: .module))
                heading(Text("Time", bundle: .module))
                heading(Text("New words", bundle: .module))
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                line(row)
                    .padding(.top, row.isPrevious ? -6 : 0)
            }
        }
        .padding(.vertical, 4)
    }

    private func line(_ row: PeriodRow) -> some View {
        let sum = row.sum
        let before = row.before
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            names(row.name, previous: row.isPrevious)
            if perDay {
                number(
                    Self.rate(sum.perDay(sum.answered)), row,
                    Trend.of(
                        sum.perDay(sum.answered), against: before?.perDay(before?.answered ?? 0)))
                number(
                    Percent.text(sum.accuracy), row,
                    Trend.of(sum.accuracy, against: before?.accuracy))
                number(
                    Self.averageTime(Int(sum.perDay(sum.seconds).rounded())), row,
                    Trend.of(sum.perDay(sum.seconds), against: before?.perDay(before?.seconds ?? 0))
                )
                number(
                    Self.rate(sum.perDay(sum.started)), row,
                    Trend.of(sum.perDay(sum.started), against: before?.perDay(before?.started ?? 0))
                )
            } else {
                number(sum.answered.formatted(), row)
                number(sum.wrong.formatted(), row)
                number(Self.time(sum.seconds), row)
                number(sum.started.formatted(), row)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// The column of the periods' names, as wide as the longest of them in every row, so the
    /// four columns of numbers line up and share what is left equally.
    private func names(_ name: Text?, previous: Bool) -> some View {
        ZStack(alignment: .leading) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                row.name.padding(.leading, row.isPrevious ? 10 : 0).hidden()
            }
            name
                .font(previous ? .caption : .subheadline)
                .padding(.leading, previous ? 10 : 0)
        }
        .font(.subheadline)
        .foregroundStyle(previous ? .tertiary : .secondary)
        .fixedSize()
    }

    /// A column's name, on two lines where the column is narrow rather than smaller than
    /// its neighbours.
    private func heading(_ text: Text) -> some View {
        text
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.trailing)
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: .bottomTrailing)
    }

    /// A number, smaller and fainter for a period before, with a small mark before it where
    /// it went up or down.
    private func number(_ value: String, _ row: PeriodRow, _ trend: Trend? = nil) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            if let trend, !row.isPrevious {
                Image(
                    systemName: trend == .up ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill"
                )
                .font(.system(size: 7))
                .foregroundStyle(.secondary)
                .accessibilityLabel(
                    trend == .up
                        ? Text("Up on the period before", bundle: .module)
                        : Text("Down on the period before", bundle: .module))
            }
            Text(verbatim: value)
                .font(
                    row.isPrevious
                        ? .subheadline.monospacedDigit() : .body.weight(.semibold).monospacedDigit()
                )
                .foregroundStyle(row.isPrevious ? .secondary : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    /// A day's average time: seconds under the minute, where a few minutes over a month
    /// would read as none, "26s"; else as the totals are.
    static func averageTime(_ seconds: Int) -> String {
        guard seconds < 60 else { return time(seconds) }
        return Duration.seconds(max(seconds, 0)).formatted(
            .units(allowed: [.seconds], width: .narrow, zeroValueUnits: .show(length: 1)))
    }

    /// A daily average: to a tenth under ten, whole past that, "2.4", "26".
    static func rate(_ value: Double) -> String {
        value < 9.95 && value > 0
            ? value.formatted(.number.precision(.fractionLength(1)))
            : Int(value.rounded()).formatted()
    }

    /// Minutes under the hour, hours to a tenth under ten, whole hours past that: "18m",
    /// "2.1h", "96h", in the units' narrow names, so the column stays narrow.
    static func time(_ seconds: Int) -> String {
        let seconds = max(seconds, 0)
        if seconds < 3600 {
            return Duration.seconds(seconds / 60 * 60).formatted(
                .units(allowed: [.minutes], width: .narrow, zeroValueUnits: .show(length: 1)))
        }
        let tenths = (seconds + 180) / 360
        if tenths < 100 {
            return Duration.seconds(tenths * 360).formatted(
                .units(allowed: [.hours], width: .narrow, fractionalPart: .show(length: 1)))
        }
        return Duration.seconds((seconds + 1800) / 3600 * 3600).formatted(
            .units(allowed: [.hours], width: .narrow))
    }
}

extension PeriodRow {
    /// Today, this week and this month, each but today unless it holds the same days as a
    /// row above it, and all time; each but all time followed by the period before it where
    /// that has anything in it. Today is compared with nothing: a day under way against a
    /// whole one reads as down until the evening.
    static func rows(
        history: [DayTally], allTime: PeriodSum, at now: Date, calendar: Calendar
    ) -> [PeriodRow] {
        let shown = Set(
            YomidoriCore.Progress.periodsAddingDays(
                [.weekOfYear, .month], at: now, calendar: calendar))
        var rows: [PeriodRow] = []
        func add(_ component: Calendar.Component, _ name: Text, _ previousName: Text) {
            let before = PeriodSum.of(component, back: 1, in: history, at: now, calendar: calendar)
            if component == .day || shown.contains(component) {
                rows.append(
                    PeriodRow(
                        name: name,
                        sum: PeriodSum.of(component, in: history, at: now, calendar: calendar),
                        before: component == .day ? nil : before))
            }
            if !before.isEmpty {
                rows.append(PeriodRow(name: previousName, sum: before, isPrevious: true))
            }
        }
        add(.day, Text("Today", bundle: .module), Text("Yesterday", bundle: .module))
        add(.weekOfYear, Text("This week", bundle: .module), Text("Last week", bundle: .module))
        add(.month, Text("This month", bundle: .module), Text("Last month", bundle: .module))
        rows.append(PeriodRow(name: Text("All time", bundle: .module), sum: allTime))
        return rows
    }
}
