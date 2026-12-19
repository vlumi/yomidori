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

/// How the kept words spread over the JLPT levels: at each level how many are on the cards
/// against how many the list has, and how many are on no list at all.
public struct JLPTCoverage: Equatable, Sendable {
    /// The levels from the easiest, N5, to N1.
    public static let levels = [5, 4, 3, 2, 1]

    public var kept: [Int: Int] = [:]
    public var listed: [Int: Int] = [:]
    public var unlisted = 0

    public init(kept: [Int: Int] = [:], listed: [Int: Int] = [:], unlisted: Int = 0) {
        self.kept = kept
        self.listed = listed
        self.unlisted = unlisted
    }

    /// The cards' levels, one per card, nil for a word on no list, against the lists' sizes.
    public static func of(levels: [Int?], listed: [Int: Int]) -> JLPTCoverage {
        var coverage = JLPTCoverage(listed: listed)
        for level in levels {
            if let level { coverage.kept[level, default: 0] += 1 } else { coverage.unlisted += 1 }
        }
        return coverage
    }

    /// The share of a level's list on the cards, 0 to 1; nil where the list is empty.
    public func share(of level: Int) -> Double? {
        guard let size = listed[level], size > 0 else { return nil }
        return min(Double(kept[level] ?? 0) / Double(size), 1)
    }

    public var isEmpty: Bool { kept.isEmpty && unlisted == 0 }
}
