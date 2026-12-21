import Foundation

/// One day's reviewing, folded from the cards' logs: how many answers to each question, how
/// many right (a "count it right" is right), the seconds spent on each, and the words started.
public struct DayTally: Equatable, Sendable {
    /// The day's start in the calendar the tallies were made with.
    public let day: Date
    public var answered: [Question: Int] = [:]
    public var right: [Question: Int] = [:]
    public var secondsAsked: [Question: Int] = [:]
    public var started = 0

    public init(day: Date) {
        self.day = day
    }

    public var total: Int { answered.values.reduce(0, +) }
    public var rightTotal: Int { right.values.reduce(0, +) }
    public var seconds: Int { secondsAsked.values.reduce(0, +) }

    /// The seconds spent on one question, or on all of them.
    public func seconds(of question: Question?) -> Int {
        question.map { secondsAsked[$0] ?? 0 } ?? seconds
    }

    /// Nil for a day with nothing answered.
    public var accuracy: Double? {
        total == 0 ? nil : Double(rightTotal) / Double(total)
    }

    public func accuracy(of question: Question) -> Double? {
        let asked = answered[question] ?? 0
        return asked == 0 ? nil : Double(right[question] ?? 0) / Double(asked)
    }

    /// Another tally's numbers added to this one's, as a week is made of its days.
    public mutating func add(_ other: DayTally) {
        for (question, count) in other.answered { answered[question, default: 0] += count }
        for (question, count) in other.right { right[question, default: 0] += count }
        for (question, count) in other.secondsAsked {
            secondsAsked[question, default: 0] += count
        }
        started += other.started
    }
}

/// What the logs say about the reviewing done, by day.
public enum Progress {
    /// A tally for every day from `from`'s to `to`'s, the quiet days included, oldest first.
    public static func tallies(
        of cards: [Card], from: Date, to: Date, calendar: Calendar = .current
    ) -> [DayTally] {
        let last = calendar.startOfDay(for: to)
        // A date gone wrong on one card must not run the chart back to year one.
        let floor = calendar.date(byAdding: .year, value: -30, to: last) ?? from
        let first = calendar.startOfDay(for: max(from, floor))
        guard first <= last else { return [] }
        var byDay: [Date: DayTally] = [:]
        var day = first
        while day <= last {
            byDay[day] = DayTally(day: day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        for card in cards {
            for entry in card.log {
                let day = entry.day(in: calendar)
                guard byDay[day] != nil else { continue }
                byDay[day]?.answered[entry.question, default: 0] += 1
                if entry.grade == .good { byDay[day]?.right[entry.question, default: 0] += 1 }
                byDay[day]?.secondsAsked[entry.question, default: 0] += entry.seconds
            }
            if let started = card.started {
                let day = calendar.startOfDay(for: started)
                byDay[day]?.started += 1
            }
        }
        return byDay.values.sorted { $0.day < $1.day }
    }

    /// Of the periods running to `now` (shortest first, as `.weekOfYear` and `.month`), those
    /// that add days to today and to every one kept before them: a week begun today, or a
    /// month begun the day this week did, holds the same days and says nothing more.
    public static func periodsAddingDays(
        _ components: [Calendar.Component], at now: Date, calendar: Calendar = .current
    ) -> [Calendar.Component] {
        var starts: Set<Date> = [calendar.startOfDay(for: now)]
        return components.filter { component in
            guard let start = calendar.dateInterval(of: component, for: now)?.start else {
                return false
            }
            return starts.insert(start).inserted
        }
    }

    /// The days summed into weeks or months (`component` is `.weekOfYear` or `.month`), each
    /// under the start of its period; `.day` gives the days back as they are.
    public static func rollUp(
        _ days: [DayTally], by component: Calendar.Component, calendar: Calendar = .current
    ) -> [DayTally] {
        guard component != .day else { return days }
        var periods: [Date: DayTally] = [:]
        var order: [Date] = []
        for day in days {
            let start = calendar.dateInterval(of: component, for: day.day)?.start ?? day.day
            if periods[start] == nil {
                periods[start] = DayTally(day: start)
                order.append(start)
            }
            periods[start]?.add(day)
        }
        return order.compactMap { periods[$0] }
    }

    /// The periods' seconds (of one question or all) summed as they go, the first period's
    /// alone first: where the time stood at the end of each.
    public static func cumulativeSeconds(_ periods: [DayTally], of question: Question?) -> [Int] {
        var sum = 0
        return periods.map { period in
            sum += period.seconds(of: question)
            return sum
        }
    }

    /// The first day anything was answered or started; nil before any.
    public static func earliest(of cards: [Card]) -> Date? {
        cards.flatMap { card in card.log.map(\.date) + [card.started].compactMap { $0 } }.min()
    }

    /// The days in a row with an answer, counted back from `date`'s day; a day not yet
    /// reviewed on doesn't break the run until it is over.
    public static func streak(of cards: [Card], at date: Date, calendar: Calendar = .current)
        -> Int
    {
        Records.streaks(of: cards, calendar: calendar)
            .first { $0.isOngoing(at: date, calendar: calendar) }?.days ?? 0
    }

    /// Everything ever answered.
    public struct Total: Equatable, Sendable {
        public var answered = 0
        public var right = 0
        public var seconds = 0

        public init(answered: Int = 0, right: Int = 0, seconds: Int = 0) {
            self.answered = answered
            self.right = right
            self.seconds = seconds
        }

        public var accuracy: Double? {
            answered == 0 ? nil : Double(right) / Double(answered)
        }
    }

    public static func total(of cards: [Card]) -> Total {
        cards.flatMap(\.log).reduce(into: Total()) { sum, entry in
            sum.answered += 1
            if entry.grade == .good { sum.right += 1 }
            sum.seconds += entry.seconds
        }
    }
}
