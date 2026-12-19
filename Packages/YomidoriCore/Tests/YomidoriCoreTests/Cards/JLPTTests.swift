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

    func testCoverageCountsTheCardsByLevelAgainstTheLists() {
        let coverage = JLPTCoverage.of(
            levels: [5, 5, 3, nil, nil, nil], listed: [5: 4, 4: 10, 3: 2])
        XCTAssertEqual(coverage.kept, [5: 2, 3: 1])
        XCTAssertEqual(coverage.unlisted, 3)
        XCTAssertEqual(coverage.share(of: 5), 0.5)
        XCTAssertEqual(coverage.share(of: 4), 0)
        XCTAssertNil(coverage.share(of: 1))
        XCTAssertFalse(coverage.isEmpty)
        XCTAssertTrue(JLPTCoverage.of(levels: [], listed: [5: 4]).isEmpty)
    }
}
