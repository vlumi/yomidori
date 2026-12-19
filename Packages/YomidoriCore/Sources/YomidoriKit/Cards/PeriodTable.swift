import SwiftUI
import YomidoriCore

/// One period's numbers, a row of the table at the top of Progress.
struct PeriodNumbers {
    let name: Text
    let reviews: Int
    let accuracy: Double?
    let seconds: Int
    let started: Int

    init(_ name: Text, _ tally: DayTally?) {
        self.name = name
        reviews = tally?.total ?? 0
        accuracy = tally?.accuracy
        seconds = tally?.seconds ?? 0
        started = tally?.started ?? 0
    }

    init(_ name: Text, total: YomidoriCore.Progress.Total, started: Int) {
        self.name = name
        reviews = total.answered
        accuracy = total.accuracy
        seconds = total.seconds
        self.started = started
    }
}

/// Today, this week, this month and all time, a row each under one row of column names:
/// the reviews, the share right, the time and the words started, so the periods read
/// against each other down a column. The week and the month are the calendar's, as the
/// charts' bars are.
struct PeriodTable: View {
    let rows: [PeriodNumbers]

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .bottom, spacing: 8) {
                names(nil)
                heading(Text("Reviews", bundle: .module))
                heading(Text("Correct", bundle: .module))
                heading(Text("Time", bundle: .module))
                heading(Text("New words", bundle: .module))
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    names(row.name)
                    number(row.reviews.formatted())
                    number(Percent.text(row.accuracy))
                    number(Self.time(row.seconds))
                    number(row.started.formatted())
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 4)
    }

    /// The column of the periods' names, as wide as the longest of them in every row, so the
    /// four columns of numbers line up and share what is left equally.
    private func names(_ name: Text?) -> some View {
        ZStack(alignment: .leading) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in row.name.hidden() }
            name
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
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

    private func number(_ value: String) -> some View {
        Text(verbatim: value)
            .font(.body.weight(.semibold).monospacedDigit())
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .trailing)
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
