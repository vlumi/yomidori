import Foundation

public protocol CardStore {
    func cards() -> [Card]
    func card(headword: String, reading: String) -> Card?
    /// Adds the sighting to the word's card, making the card if there is none, and puts the
    /// card into `collection` when one is given.
    @discardableResult
    func keep(
        _ sighting: Sighting, headword: String, reading: String, entryID: Int?, collection: UUID?
    ) throws -> Card
    func remove(_ card: Card) throws
    func update(_ card: Card) throws
}

/// A word to keep with no sentence: its headword, the reading it is filed under and its
/// dictionary entry.
public struct NewWord: Sendable {
    public let headword: String
    public let reading: String
    public let entryID: Int?

    public init(headword: String, reading: String, entryID: Int?) {
        self.headword = headword
        self.reading = reading
        self.entryID = entryID
    }
}

public struct ReviewItem: Hashable, Sendable {
    public let card: Card
    public let question: Question

    public init(card: Card, question: Question) {
        self.card = card
        self.question = question
    }

    var recency: Date {
        card.state(for: question)?.lastReview ?? card.started ?? card.created
    }
}

extension CardStore {
    @discardableResult
    public func keep(_ sighting: Sighting, headword: String, reading: String, entryID: Int?)
        throws -> Card
    {
        try keep(sighting, headword: headword, reading: reading, entryID: entryID, collection: nil)
    }

    /// Takes the collection off every card in it, as when the collection is deleted.
    public func forget(collection: UUID) throws {
        for var card in cards() where card.collectionIDs.contains(collection) {
            card.remove(from: collection)
            try update(card)
        }
    }

    public func waiting() -> [Card] {
        cards().filter(\.isWaiting)
    }

    public func card(id: UUID) -> Card? {
        cards().first { $0.id == id }
    }

    /// Answers on the card as the store holds it now, not as the item took it: the items of
    /// one card share the card, and each answer changes it.
    @discardableResult
    public func answer(
        _ item: ReviewItem, grade: Grade, at date: Date, reconciled: Bool = false,
        accepting meaning: String? = nil, glosses: [String] = [], seconds: Int = 0,
        retention: Double = FSRS.desiredRetention
    ) throws -> Card {
        var card = self.card(id: item.card.id) ?? item.card
        if let meaning { card.addAnswer(meaning, glosses: glosses) }
        card.answer(
            item.question, grade: grade, at: date, reconciled: reconciled, seconds: seconds,
            retention: retention)
        try update(card)
        return card
    }

    /// A card contributes an item per due question, the reading before the meaning before
    /// the pitch; `asksPitch` says which cards have a pitch to ask. The most recently
    /// answered come first, a just-started card counting from its start; a review shuffles
    /// them, so the order is only the count's and the tests'.
    public func dueItems(at date: Date, asksPitch: (Card) -> Bool = { _ in false }) -> [ReviewItem]
    {
        cards().flatMap { card in
            card.dueQuestions(at: date, asksPitch: asksPitch(card)).map {
                ReviewItem(card: card, question: $0)
            }
        }
        .sorted { first, second in
            let (a, b) = (first.recency, second.recency)
            return a == b ? first.question.rawValue < second.question.rawValue : a > b
        }
    }
}

/// One JSON document, written whole and atomically on every change.
public final class FileCardStore: CardStore, Sendable {
    public let file: RecordFile<Card>
    public var url: URL { file.url }

    public init(url: URL) {
        file = RecordFile(
            url: url, label: "fi.misaki.yomidori.cards", key: { $0.id.uuidString },
            merging: { $0.merged(with: $1) })
    }

    public func cards() -> [Card] {
        file.records()
    }

    public func card(headword: String, reading: String) -> Card? {
        cards().first { $0.headword == headword && $0.reading == reading }
    }

    public func keep(
        _ sighting: Sighting, headword: String, reading: String, entryID: Int?, collection: UUID?
    ) throws -> Card {
        try file.write { cards in
            let index: Int
            if let found = cards.firstIndex(where: {
                $0.headword == headword && $0.reading == reading
            }) {
                cards[found].add(sighting)
                index = found
            } else {
                cards.append(
                    Card(
                        headword: headword, reading: reading, entryID: entryID,
                        sightings: [sighting], created: sighting.date))
                index = cards.count - 1
            }
            if let collection { cards[index].add(to: collection) }
            return cards[index]
        }
    }

    /// Many words kept in one write, as picked from a level's list: each one not kept yet
    /// becomes a waiting card with no sentence, its entry's id on it; the number kept.
    @discardableResult
    public func keep(
        _ words: [NewWord], at date: Date, collection: UUID?
    ) throws -> Int {
        try file.write { cards in
            var kept = 0
            var known = Set(cards.map(\.wordKey))
            for word in words
            where known.insert(WordKey.of(headword: word.headword, reading: word.reading)).inserted
            {
                var card = Card(
                    headword: word.headword, reading: word.reading, entryID: word.entryID,
                    sightings: [
                        Sighting(
                            sentence: "", surface: word.headword, offset: 0, source: nil,
                            date: date)
                    ], created: date)
                if let collection { card.add(to: collection) }
                cards.append(card)
                kept += 1
            }
            return kept
        }
    }

    public func remove(_ card: Card) throws {
        try file.write { $0.removeAll { $0.id == card.id } }
    }

    /// Every answer logged before zones were kept gets `zone`; nothing is written when
    /// none needed it. How many were stamped.
    @discardableResult
    public func stampZones(_ zone: TimeZone = .current) throws -> Int {
        guard cards().contains(where: { $0.log.contains { $0.zoneOffset == nil } }) else {
            return 0
        }
        return try file.write { cards in
            var stamped = 0
            for index in cards.indices { stamped += cards[index].stampZones(zone) }
            return stamped
        }
    }

    public func update(_ card: Card) throws {
        try file.write { cards in
            guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
            cards[index] = card
        }
    }

    /// Many cards put in a collection in one write, as a batch chosen in the list; the
    /// number it was new to.
    @discardableResult
    public func add(_ ids: Set<UUID>, to collection: UUID) throws -> Int {
        try file.write { cards in
            var changed = 0
            for index in cards.indices
            where ids.contains(cards[index].id) && !cards[index].collectionIDs.contains(collection)
            {
                cards[index].add(to: collection)
                changed += 1
            }
            return changed
        }
    }

    /// Takes the collection off every card in it in one write, not one a card: a collection
    /// of thousands rewrote the file thousands of times, on the main thread.
    public func forget(collection: UUID) throws {
        try file.write { cards in
            for index in cards.indices where cards[index].collectionIDs.contains(collection) {
                cards[index].remove(from: collection)
            }
        }
    }

    /// Many cards taken out of a collection in one write; the number that were in it.
    @discardableResult
    public func remove(_ ids: Set<UUID>, from collection: UUID) throws -> Int {
        try file.write { cards in
            var changed = 0
            for index in cards.indices
            where ids.contains(cards[index].id) && cards[index].collectionIDs.contains(collection) {
                cards[index].remove(from: collection)
                changed += 1
            }
            return changed
        }
    }

    /// Many changes in one write, as an import makes them.
    public func replaceAll(_ transform: ([Card]) -> [Card]) throws {
        try file.write { $0 = transform($0) }
    }

    public func applyRemote(saving saved: [Card], deleting deleted: Set<UUID>) throws {
        try file.write(.remote) {
            $0.apply(saving: saved, deleting: Set(deleted.map(\.uuidString)), key: \.id.uuidString)
        }
    }
}
