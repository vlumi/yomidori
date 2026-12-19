import SwiftUI
import YomidoriCore

/// The head of a word's screen — an entry, a card, a lesson's card: the word large with its
/// reading and pitch as the details have them, the dictionary button beside, and whatever
/// else the screen puts there; the word's JLPT level under it, where the lists have one.
struct WordHeader<Trailing: View>: View {
    let headword: String
    let reading: String
    let details: WordDetails
    @ViewBuilder var trailing: () -> Trailing

    init(
        headword: String, reading: String, details: WordDetails,
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        self.headword = headword
        self.reading = reading
        self.details = details
        self.trailing = trailing
    }

    var body: some View {
        Section {
            WordTitle(
                headword: headword, reading: reading, accent: details.accent(of: reading),
                estimate: details.estimate,
                // The dictionary's spelling beside a card headed as the book has it.
                dictionaryForm: details.entry?.headword.nonEmpty(unless: headword),
                font: .largeTitle
            ) {
                DictionaryButton(term: headword)
                    .labelStyle(.iconOnly)
                    .help(Text("Dictionary", bundle: .module))
                trailing()
            }
        } footer: {
            // Quiet, under the word: a level to place it by, not a goal.
            if let level = details.entry?.jlpt {
                Text(verbatim: "JLPT N\(level)")
            }
        }
    }
}
