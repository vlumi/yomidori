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
                .init(entry: 1, level: 5, rank: .egg),
                .init(entry: 2, level: 5, rank: .chick),
                .init(entry: 3, level: 5, rank: .migrating),
                .init(entry: 4, level: 3, rank: .nest),
                .init(entry: 4, level: 3, rank: .hatchling),
                .init(entry: nil, level: nil, rank: .egg),
                .init(entry: nil, level: nil, rank: .flying),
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
        // Two cards of one word are one word of the list.
        XCTAssertEqual(coverage.unkept(at: 5), 1)
        XCTAssertEqual(coverage.unkept(at: 3), 1)
        XCTAssertEqual(coverage.unkept(at: 4), 10)
        XCTAssertEqual(coverage.unkept(at: 2), 0)
    }

    func testTheUnkeptWordsAreThoseWithNeitherACardsEntryNorItsWord() {
        func word(_ id: Int, _ kanji: String, _ reading: String) -> DictionaryEntry {
            DictionaryEntry(
                id: id, kanji: [kanji], readings: [reading],
                senses: [DictionaryEntry.Sense(partsOfSpeech: ["n"], glosses: ["g"])], common: true,
                jlpt: 5)
        }
        let listed = [word(1, "生", "なま"), word(2, "街", "まち"), word(3, "雨", "あめ")]
        let unkept = JLPTCoverage.unkept(listed, entries: [2], words: ["雨 あめ"])
        XCTAssertEqual(unkept.map(\.id), [1])
    }
}
