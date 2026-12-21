import Foundation

/// A period's numbers for the table at the top of Progress, summed from the daily history,
/// with the calendar days it spans, which its daily averages divide by: every day of a
/// period over, the days so far, today among them, of one under way. Calendar days, not
/// days studied, so an average is the pace kept.
public struct PeriodSum: Equatable, Sendable {
    public var answered = 0
    public var right = 0
    public var seconds = 0
    public var started = 0
    public var days = 0

    public init(
        answered: Int = 0, right: Int = 0, seconds: Int = 0, started: Int = 0, days: Int = 0
    ) {
        self.answered = answered
        self.right = right
        self.seconds = seconds
        self.started = started
        self.days = days
    }

    public var wrong: Int { answered - right }

    /// Nil for a period with nothing answered.
    public var accuracy: Double? {
        answered == 0 ? nil : Double(right) / Double(answered)
    }

    /// Nothing answered and nothing started: a period not worth a row.
    public var isEmpty: Bool { answered == 0 && started == 0 }

    /// A count spread over the period's days.
    public func perDay(_ count: Int) -> Double {
        days == 0 ? 0 : Double(count) / Double(days)
    }

    /// The period of `component` (a day, a week or a month, the calendar's) holding `now`,
    /// or the one `back` before it, from the history's days within it.
    public static func of(
        _ component: Calendar.Component, back: Int = 0, in history: [DayTally], at now: Date,
        calendar: Calendar = .current
    ) -> PeriodSum {
        guard
            let date = calendar.date(byAdding: component, value: -back, to: now),
            let period = calendar.dateInterval(of: component, for: date)
        else { return PeriodSum() }
        let today = calendar.startOfDay(for: now)
        // The period under way ends with today; one over, with its last day.
        let end = min(period.end, calendar.date(byAdding: .day, value: 1, to: today) ?? period.end)
        var sum = PeriodSum(days: Self.days(from: period.start, to: end, calendar: calendar))
        for day in history where day.day >= period.start && day.day < end {
            sum.answered += day.total
            sum.right += day.rightTotal
            sum.seconds += day.seconds
            sum.started += day.started
        }
        return sum
    }

    /// Everything, over the days from `first` to today.
    public static func allTime(
        _ total: Progress.Total, started: Int, since first: Date?, at now: Date,
        calendar: Calendar = .current
    ) -> PeriodSum {
        let today = calendar.startOfDay(for: now)
        let start = first.map { calendar.startOfDay(for: $0) } ?? today
        return PeriodSum(
            answered: total.answered, right: total.right, seconds: total.seconds,
            started: started,
            days: Self.days(
                from: start, to: calendar.date(byAdding: .day, value: 1, to: today) ?? today,
                calendar: calendar))
    }

    /// The days from one midnight to another, whatever the clocks did between.
    private static func days(from start: Date, to end: Date, calendar: Calendar) -> Int {
        max(calendar.dateComponents([.day], from: start, to: end).day ?? 0, 0)
    }
}

/// Which way a number went against the period before: a change of a twentieth or less is
/// none.
public enum Trend: Sendable {
    case up
    case down

    public static func of(_ value: Double?, against before: Double?) -> Trend? {
        guard let value, let before else { return nil }
        let change = value - before
        guard abs(change) > max(abs(before), abs(value)) * 0.05 else { return nil }
        return change > 0 ? .up : .down
    }
}
