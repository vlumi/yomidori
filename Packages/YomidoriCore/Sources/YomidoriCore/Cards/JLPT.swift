/// Which JLPT level the card list lets through: every card, one level, or the words on no
/// list. Kept as a number: the level itself, 5 for N5 to 1 for N1, 0 for every card and 6
/// for none.
public enum JLPTFilter: Int, CaseIterable, Sendable {
    case every = 0
    case n5 = 5
    case n4 = 4
    case n3 = 3
    case n2 = 2
    case n1 = 1
    case unlisted = 6

    /// Whether a word of `level` (nil for one on no list) passes.
    public func admits(_ level: Int?) -> Bool {
        switch self {
        case .every: return true
        case .unlisted: return level == nil
        default: return level == rawValue
        }
    }
}

/// How the kept words spread over the JLPT levels: at each level the cards by rank, against
/// how many words the level's list has, and the cards on no list, by rank too.
public struct JLPTCoverage: Equatable, Sendable {
    /// The levels from the easiest, N5, to N1.
    public static let levels = [5, 4, 3, 2, 1]

    /// The cards at each level, by rank.
    public var kept: [Int: [Rank: Int]] = [:]
    public var listed: [Int: Int] = [:]
    /// The cards on no list, by rank.
    public var unlisted: [Rank: Int] = [:]
    /// The list's words with a card at each level, by entry id: two cards of one word (街
    /// read まち and がい) are one word of the list.
    public var keptEntries: [Int: Set<Int>] = [:]

    public init(
        kept: [Int: [Rank: Int]] = [:], listed: [Int: Int] = [:], unlisted: [Rank: Int] = [:]
    ) {
        self.kept = kept
        self.listed = listed
        self.unlisted = unlisted
    }

    /// A card as the coverage counts it: its dictionary entry, its level (nil for a word on
    /// no list) and its rank.
    public struct Counted: Sendable {
        public let entry: Int?
        public let level: Int?
        public let rank: Rank

        public init(entry: Int?, level: Int?, rank: Rank) {
            self.entry = entry
            self.level = level
            self.rank = rank
        }
    }

    /// The cards against the lists' sizes.
    public static func of(cards: [Counted], listed: [Int: Int]) -> JLPTCoverage {
        var coverage = JLPTCoverage(listed: listed)
        for card in cards {
            if let level = card.level {
                coverage.kept[level, default: [:]][card.rank, default: 0] += 1
                if let entry = card.entry { coverage.keptEntries[level, default: []].insert(entry) }
            } else {
                coverage.unlisted[card.rank, default: 0] += 1
            }
        }
        return coverage
    }

    /// The cards at a level, nil for those on no list.
    public func ranks(at level: Int?) -> [Rank: Int] {
        level.map { kept[$0] ?? [:] } ?? unlisted
    }

    /// How many cards a level has, nil for those on no list.
    public func count(at level: Int?) -> Int {
        ranks(at: level).values.reduce(0, +)
    }

    /// How many of them are started: hatched or further, neither waiting nor shelved.
    public func started(at level: Int?) -> Int {
        ranks(at: level).filter { $0.key >= .hatchling }.values.reduce(0, +)
    }

    /// How many of a level's words have no card yet.
    public func unkept(at level: Int) -> Int {
        max((listed[level] ?? 0) - (keptEntries[level]?.count ?? 0), 0)
    }

    /// The words of a level's list without a card: neither a card's entry nor a card's word
    /// (a card kept before its entry's id was, or by another reading's spelling). In the
    /// list's order.
    public static func unkept(
        _ listed: [DictionaryEntry], entries: Set<Int>, words: Set<String>
    ) -> [DictionaryEntry] {
        listed.filter { !entries.contains($0.id) && !words.contains($0.wordKey) }
    }

    /// The most cards any one level has, the scale when the bars are drawn against the cards.
    public var largestLevel: Int {
        Self.levels.map { count(at: $0) }.max() ?? 0
    }

    public var isEmpty: Bool { kept.isEmpty && unlisted.isEmpty }
}
