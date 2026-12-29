import Foundation

/// How far a card has come, in birds: bands on the reading's stability. The nest, the shelf,
/// is the floor; the egg waits; nothing retires, a migrating bird still comes back.
public enum Rank: Int, CaseIterable, Comparable, Sendable {
    /// Shelved: outside the climb, so no number of its own.
    case nest = -1
    /// Waiting for a lesson: the climb's 0.
    case egg = 0
    case hatchling
    case chick
    case fledgling
    case flying
    case migrating

    /// The number a card shows for its rank, 0 for the egg to 5 for the migrating bird; the
    /// nest has none.
    public var number: Int? { self == .nest ? nil : rawValue }

    /// Its place in `allCases`, the nest first: what a stored count is indexed by.
    public var index: Int { rawValue + 1 }

    /// The days of stability a rank begins at.
    public static let bands: [(rank: Rank, days: Double)] = [
        (.hatchling, 0), (.chick, 7), (.fledgling, 30), (.flying, 120), (.migrating, 365),
    ]

    public init(stability: Double) {
        self = Self.bands.last { stability >= $0.days }?.rank ?? .hatchling
    }

    public static func < (lhs: Rank, rhs: Rank) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension Card {
    /// Waiting is the egg, shelved the nest; a started card ranks by its reading's stability,
    /// a hatchling until the first answer.
    /// The card stands where its weakest question stands: the lowest of the reading's and
    /// the meaning's ranks, and the pitch's once it has been asked — a card with no pitch
    /// to ask is not held to a question it never gets.
    public var rank: Rank {
        questions(asksPitch: pitchReview != nil).map(rank(for:)).min() ?? rank(for: .meaning)
    }

    /// The rank of one of the card's questions, each climbing at its own pace, a hatchling
    /// until first answered.
    public func rank(for question: Question) -> Rank {
        if shelved { return .nest }
        guard started != nil else { return .egg }
        return state(for: question).map { Rank(stability: $0.stability) } ?? .hatchling
    }
}

/// The next rank a question reaches, if every answer from here on is right and given on
/// its due date: how many answers it takes and the day of the last. A late answer can
/// count for a little more, so this is the pace kept, not a promise.
public struct NextRank: Equatable, Sendable {
    public let rank: Rank
    public let answers: Int
    public let date: Date

    public init(rank: Rank, answers: Int, date: Date) {
        self.rank = rank
        self.answers = answers
        self.date = date
    }
}

extension Card {
    /// The rank above where `question` stands, reached by right answers on time: nil for a
    /// card waiting or shelved, and for a migrating bird, which has none above.
    public func nextRank(
        for question: Question, at now: Date, retention: Double = FSRS.desiredRetention
    ) -> NextRank? {
        let current = rank(for: question)
        guard current >= .hatchling, current < .migrating else { return nil }
        var state = self.state(for: question)
        var date = max(state?.due ?? now, now)
        // Each right answer at least doubles a young stability, so a year is a dozen steps.
        for answers in 1...40 {
            let next = FSRS.review(state, grade: .good, at: date, retention: retention)
            let reached = Rank(stability: next.stability)
            if reached > current { return NextRank(rank: reached, answers: answers, date: date) }
            state = next
            date = next.due
        }
        return nil
    }
}
