import XCTest

@testable import YomidoriCore

final class JLPTTests: XCTestCase {
    func testTheFilterLetsThroughOneLevelEveryCardOrTheUnlisted() {
        XCTAssertTrue(JLPTFilter.every.admits(nil))
        XCTAssertTrue(JLPTFilter.every.admits(3))
        XCTAssertTrue(JLPTFilter.n3.admits(3))
        XCTAssertFalse(JLPTFilter.n3.admits(2))
        XCTAssertFalse(JLPTFilter.n3.admits(nil))
        XCTAssertTrue(JLPTFilter.unlisted.admits(nil))
        XCTAssertFalse(JLPTFilter.unlisted.admits(5))
        XCTAssertEqual(JLPTFilter(rawValue: 5), .n5)
    }

    func testCoverageCountsTheCardsByLevelAndRankAgainstTheLists() {
        let coverage = JLPTCoverage.of(
            cards: [
                (5, .egg), (5, .chick), (5, .migrating), (3, .nest), (3, .hatchling),
                (nil, .egg), (nil, .flying),
            ],
            listed: [5: 4, 4: 10, 3: 2])
        XCTAssertEqual(coverage.kept[5], [.egg: 1, .chick: 1, .migrating: 1])
        XCTAssertEqual(coverage.count(at: 5), 3)
        XCTAssertEqual(coverage.started(at: 5), 2)
        // Shelved and waiting are not started.
        XCTAssertEqual(coverage.count(at: 3), 2)
        XCTAssertEqual(coverage.started(at: 3), 1)
        XCTAssertEqual(coverage.count(at: 4), 0)
        XCTAssertEqual(coverage.count(at: nil), 2)
        XCTAssertEqual(coverage.started(at: nil), 1)
        XCTAssertEqual(coverage.largestLevel, 3)
        XCTAssertFalse(coverage.isEmpty)
        XCTAssertTrue(JLPTCoverage.of(cards: [], listed: [5: 4]).isEmpty)
    }
}
