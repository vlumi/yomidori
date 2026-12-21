import XCTest

@testable import YomidoriCore

final class PeriodSumTests: XCTestCase {
    private var calendar: Calendar!

    override func setUp() {
        calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        calendar.firstWeekday = 2
    }

    private func date(_ month: Int, _ day: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    private func tally(_ month: Int, _ day: Int, answered: Int, right: Int, started: Int = 0)
        -> DayTally
    {
        var tally = DayTally(day: date(month, day))
        tally.answered[.reading] = answered
        tally.right[.reading] = right
        tally.secondsAsked[.reading] = answered * 10
        tally.started = started
        return tally
    }

    /// Wednesday 3 June 2026, the month begun on the Monday.
    private var history: [DayTally] {
        [
            tally(5, 25, answered: 10, right: 8, started: 2),
            tally(5, 31, answered: 5, right: 5),
            tally(6, 1, answered: 4, right: 2),
            tally(6, 2, answered: 6, right: 3, started: 1),
            tally(6, 3, answered: 3, right: 3),
        ]
    }

    func testAPeriodUnderWayCountsItsDaysSoFarAndOneOverAllOfThem() {
        let now = date(6, 3, hour: 15)
        let today = PeriodSum.of(.day, in: history, at: now, calendar: calendar)
        XCTAssertEqual(today, PeriodSum(answered: 3, right: 3, seconds: 30, days: 1))
        let yesterday = PeriodSum.of(.day, back: 1, in: history, at: now, calendar: calendar)
        XCTAssertEqual(
            yesterday, PeriodSum(answered: 6, right: 3, seconds: 60, started: 1, days: 1))
        let week = PeriodSum.of(.weekOfYear, in: history, at: now, calendar: calendar)
        XCTAssertEqual(week.answered, 13)
        XCTAssertEqual(week.wrong, 5)
        XCTAssertEqual(week.days, 3)
        let lastWeek = PeriodSum.of(.weekOfYear, back: 1, in: history, at: now, calendar: calendar)
        XCTAssertEqual(lastWeek.answered, 15)
        XCTAssertEqual(lastWeek.started, 2)
        XCTAssertEqual(lastWeek.days, 7)
        XCTAssertEqual(lastWeek.perDay(lastWeek.answered), 15.0 / 7)
        let lastMonth = PeriodSum.of(.month, back: 1, in: history, at: now, calendar: calendar)
        XCTAssertEqual(lastMonth.answered, 15)
        XCTAssertEqual(lastMonth.days, 31)
        let before = PeriodSum.of(.month, back: 2, in: history, at: now, calendar: calendar)
        XCTAssertTrue(before.isEmpty)
        XCTAssertNil(before.accuracy)
    }

    func testAllTimeRunsFromTheFirstDayThroughToday() {
        let sum = PeriodSum.allTime(
            Progress.Total(answered: 28, right: 21, seconds: 280), started: 3,
            since: date(5, 25, hour: 20), at: date(6, 3, hour: 15), calendar: calendar)
        XCTAssertEqual(sum.days, 10)
        XCTAssertEqual(sum.wrong, 7)
        XCTAssertEqual(sum.perDay(sum.answered), 2.8)
        XCTAssertEqual(
            PeriodSum.allTime(
                Progress.Total(), started: 0, since: nil, at: date(6, 3), calendar: calendar
            )
            .days, 1)
    }

    func testATrendIsAChangeOfMoreThanATwentieth() {
        XCTAssertEqual(Trend.of(26, against: 21), .up)
        XCTAssertEqual(Trend.of(0.80, against: 0.90), .down)
        XCTAssertNil(Trend.of(20, against: 21))
        XCTAssertEqual(Trend.of(1, against: 0), .up)
        XCTAssertNil(Trend.of(0, against: 0))
        XCTAssertNil(Trend.of(nil, against: 3))
        XCTAssertNil(Trend.of(3, against: nil))
    }
}
