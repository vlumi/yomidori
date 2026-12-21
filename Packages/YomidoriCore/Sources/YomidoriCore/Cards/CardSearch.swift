import Foundation

/// A card found by what is typed: kana in either script anywhere in its reading or its
/// headword, kanji in its headword, or part of one of its meanings, case and accents aside.
public enum CardSearch {
    public static func matches(_ card: Card, _ query: String, meanings: [String]) -> Bool {
        matches(words: [card.headword, card.reading], meanings: meanings, query)
    }

    /// A dictionary entry found the same way, by any of its kanji forms and readings and
    /// any of its glosses.
    public static func matches(_ entry: DictionaryEntry, _ query: String) -> Bool {
        matches(
            words: entry.kanji + entry.readings, meanings: entry.senses.flatMap(\.glosses), query)
    }

    private static func matches(words: [String], meanings: [String], _ query: String) -> Bool {
        let typed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !typed.isEmpty else { return true }
        let kana = Kana.hiragana(typed)
        if words.contains(where: { Kana.hiragana($0).contains(kana) }) {
            return true
        }
        return meanings.contains {
            $0.range(of: typed, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
}
