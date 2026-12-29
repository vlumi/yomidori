import XCTest

@testable import YomidoriCore

final class RankTests: XCTestCase {
    func testTheBandsOnStability() {
        XCTAssertEqual(Rank(stability: 0.4), .hatchling)
        XCTAssertEqual(Rank(stability: 6.9), .hatchling)
        XCTAssertEqual(Rank(stability: 7), .chick)
        XCTAssertEqual(Rank(stability: 30), .fledgling)
        XCTAssertEqual(Rank(stability: 119), .fledgling)
        XCTAssertEqual(Rank(stability: 120), .flying)
        XCTAssertEqual(Rank(stability: 400), .migrating)
    }

    func testACardsRankFollowsItsStack() {
        var card = Card(
            headword: "樹皮", reading: "じゅひ", entryID: nil, sightings: [], created: Date())
        XCTAssertEqual(card.rank, .egg)
        card.start(at: Date())
        XCTAssertEqual(card.rank, .hatchling)
        card.answer(.reading, grade: .good, at: Date())
        XCTAssertEqual(card.rank, .hatchling)
        card.shelve()
        XCTAssertEqual(card.rank, .nest)
        XCTAssertTrue(Rank.egg < Rank.migrating)
        XCTAssertTrue(Rank.nest < Rank.egg)
        XCTAssertEqual(Rank.allCases.first, .nest)
    }

    func testTheNumbersCountFromTheEgg() {
        XCTAssertNil(Rank.nest.number)
        XCTAssertEqual(Rank.egg.number, 0)
        XCTAssertEqual(Rank.hatchling.number, 1)
        XCTAssertEqual(Rank.migrating.number, 5)
        XCTAssertEqual(Rank.allCases.map(\.index), Array(0..<Rank.allCases.count))
        let snapshot = RankSnapshot(day: Date(), counts: [1, 2, 3, 4, 5, 6, 7])
        XCTAssertEqual(snapshot.count(of: .nest), 1)
        XCTAssertEqual(snapshot.count(of: .egg), 2)
        XCTAssertEqual(snapshot.count(of: .migrating), 7)
    }

    func testEachQuestionHasARankOfItsOwn() {
        var card = Card(
            headword: "樹皮", reading: "じゅひ", entryID: nil, sightings: [], created: Date())
        XCTAssertEqual(card.rank(for: .meaning), .egg)
        card.start(at: Date())
        XCTAssertEqual(card.rank(for: .meaning), .hatchling)
        card.meaningReview = ReviewState(
            stability: 40, difficulty: 5, due: Date(), lastReview: Date(), reviews: 3, lapses: 0)
        XCTAssertEqual(card.rank(for: .meaning), .fledgling)
        XCTAssertEqual(card.rank(for: .reading), .hatchling)
        // The card's own rank is its weakest question's.
        XCTAssertEqual(card.rank, .hatchling)
        card.review = card.meaningReview
        XCTAssertEqual(card.rank, .fledgling)
        // A pitch never asked does not hold the card back; one asked and young does.
        card.pitchReview = ReviewState(
            stability: 1, difficulty: 5, due: Date(), lastReview: Date(), reviews: 1, lapses: 0)
        XCTAssertEqual(card.rank, .hatchling)
        let snapshot = RankSnapshot.of([card], day: Date())
        XCTAssertEqual(snapshot.count(of: .fledgling, for: .meaning), 1)
        XCTAssertEqual(snapshot.count(of: .fledgling, for: .reading), 1)
        XCTAssertEqual(snapshot.count(of: .hatchling, for: .pitch), 1)
        // The card's own count follows its weakest question.
        XCTAssertEqual(snapshot.count(of: .hatchling), 1)
        // An old snapshot, without the questions apart.
        let old = RankSnapshot(day: Date(), counts: [0, 0, 1, 0, 0, 0, 0])
        XCTAssertFalse(old.hasQuestions)
        XCTAssertNil(old.count(of: .hatchling, for: .reading))
        let upcoming = Upcoming.of([card], from: Date(), days: 1, question: .meaning)
        XCTAssertEqual(upcoming.questions, 1)
        XCTAssertEqual(upcoming.counts[.fledgling], 1)
        XCTAssertEqual(upcoming.questionCounts[.meaning], 1)
        let all = Upcoming.of([card], from: Date(), days: 1)
        XCTAssertEqual(all.questionCounts[.reading], 1)
        XCTAssertEqual(all.questionCounts[.meaning], 1)
        XCTAssertEqual(all.slots.first { $0.questions > 0 }?.questionShares.count, 2)
        // Each at its own rank, not the card's, which its young pitch holds at hatchling.
        XCTAssertEqual(all.counts, [.fledgling: 2])
    }

    func testTheNextRankComesByRightAnswersOnTime() throws {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var card = Card(
            headword: "樹皮", reading: "じゅひ", entryID: nil, sightings: [], created: start)
        XCTAssertNil(card.nextRank(for: .reading, at: start))
        card.start(at: start)
        card.answer(.reading, grade: .good, at: start)
        let next = try XCTUnwrap(card.nextRank(for: .reading, at: start))
        XCTAssertEqual(next.rank, .chick)
        XCTAssertGreaterThanOrEqual(next.answers, 1)
        // Replayed by hand, the same answers on the same days reach the same rank.
        var replay = card
        var date = try XCTUnwrap(card.review?.due)
        for _ in 1...next.answers {
            XCTAssertLessThanOrEqual(date, next.date)
            replay.answer(.reading, grade: .good, at: date)
            date = try XCTUnwrap(replay.review?.due)
        }
        XCTAssertEqual(replay.rank(for: .reading), .chick)
        // A question never asked starts from now; one overdue is answered now.
        let unasked = try XCTUnwrap(card.nextRank(for: .meaning, at: start))
        XCTAssertGreaterThanOrEqual(unasked.date, start)
        let later = start.addingTimeInterval(90 * 86_400)
        XCTAssertEqual(card.nextRank(for: .reading, at: later)?.answers, 1)
        XCTAssertEqual(card.nextRank(for: .reading, at: later)?.date, later)
    }

    func testNoNextRankAboveTheMigratingBirdOrOffTheClimb() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var card = Card(
            headword: "樹皮", reading: "じゅひ", entryID: nil, sightings: [], created: now)
        card.start(at: now)
        card.review = ReviewState(
            stability: 400, difficulty: 5, due: now, lastReview: now, reviews: 9, lapses: 0)
        XCTAssertEqual(card.rank(for: .reading), .migrating)
        XCTAssertNil(card.nextRank(for: .reading, at: now))
        card.shelve()
        XCTAssertNil(card.nextRank(for: .meaning, at: now))
    }
}
