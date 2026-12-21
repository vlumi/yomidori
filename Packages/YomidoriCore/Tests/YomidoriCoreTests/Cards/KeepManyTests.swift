import XCTest

@testable import YomidoriCore

/// Words kept many at once with no sentence, as from a JLPT level's list.
final class KeepManyTests: XCTestCase {
    private var url: URL!

    override func setUp() {
        url = FileManager.default.temporaryDirectory
            .appendingPathComponent("cards-\(UUID().uuidString).json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: url)
    }

    func testManyWordsAreKeptInOneWriteWaitingWithNoSentenceAndNoneTwice() throws {
        let store = FileCardStore(url: url)
        try store.keep(
            Sighting(
                sentence: "彼女は黙って頷いた。", surface: "頷い", offset: 6, source: nil,
                date: Date(timeIntervalSince1970: 1_000_000)),
            headword: "頷く", reading: "うなずく", entryID: 1270080)
        var writes = 0
        store.file.onChange = { _, _ in writes += 1 }
        let date = Date(timeIntervalSince1970: 3_000_000)
        let kept = try store.keep(
            [
                NewWord(headword: "頷く", reading: "うなずく", entryID: 1270080),
                NewWord(headword: "生地", reading: "きじ", entryID: 1381650),
                NewWord(headword: "街", reading: "まち", entryID: 1382420),
                NewWord(headword: "生地", reading: "きじ", entryID: 1381650),
            ],
            at: date, collection: nil)
        XCTAssertEqual(kept, 2)
        XCTAssertEqual(writes, 1)
        XCTAssertEqual(store.cards().count, 3)
        let fabric = try XCTUnwrap(store.card(headword: "生地", reading: "きじ"))
        XCTAssertEqual(fabric.entryID, 1381650)
        XCTAssertEqual(fabric.sightings.map(\.sentence), [""])
        XCTAssertEqual(fabric.created, date)
        XCTAssertTrue(fabric.isWaiting)
        // The one kept before keeps its sentence and gains no sighting.
        XCTAssertEqual(store.card(headword: "頷く", reading: "うなずく")?.sightings.count, 1)
    }

    func testKeptManyIntoACollection() throws {
        let store = FileCardStore(url: url)
        let collection = UUID()
        try store.keep(
            [NewWord(headword: "街", reading: "まち", entryID: 1382420)], at: Date(),
            collection: collection)
        XCTAssertEqual(store.cards().first?.collectionIDs, [collection])
    }
}
