import SwiftUI
import YomidoriCore
import YomidoriDictionary

/// A JLPT level's words with no card yet, for filling the gaps before a test: common words
/// first, then by reading, each with its first meaning. A row opens the word as a search
/// result does; its button keeps it, a card with no sentence that waits for a lesson, as
/// Keep in the dictionary makes. Several are kept at once by picking them, in one write:
/// through *Select* on the phone, by picking rows on the Mac. A word kept, here or anywhere,
/// leaves the list.
struct JLPTUnkeptView: View {
    /// 5 for N5 to 1 for N1.
    let level: Int
    /// The level's whole list, read once.
    @State private var listed: [DictionaryEntry]?
    @State private var keptEntries: Set<Int> = []
    @State private var keptWords: Set<String> = []
    @State private var query = ""
    @State fileprivate var picked: Set<Int> = []
    @State private var beat: HapticBeat?
    #if os(iOS)
    @State fileprivate var editMode: EditMode = .inactive
    #else
    @State fileprivate var opened: DictionaryEntry?
    #endif

    var body: some View {
        let shown = unkept.filter { CardSearch.matches($0, query) }
        list(shown)
            .searchable(text: $query, prompt: Text("Kana, kanji, or English", bundle: .module))
            .navigationTitle(Text("Not kept at N\(level)", bundle: .module))
            .safeAreaInset(edge: .bottom) {
                if !picked.isEmpty {
                    Button {
                        keep(shown.filter { picked.contains($0.id) })
                    } label: {
                        Label {
                            Text("Keep \(picked.count)", bundle: .module)
                        } icon: {
                            Image(systemName: "plus.rectangle.on.rectangle")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(.bar)
                }
            }
            .task(id: level) {
                let level = level
                listed = await Task.detached(priority: .userInitiated) {
                    JMdict.bundled?.entries(atJLPTLevel: level) ?? []
                }.value
            }
            .haptics(beat)
            .onAppear(perform: reloadKept)
            .onReceive(Cards.changes(of: [.card])) { _ in reloadKept() }
    }

    /// Picking rows on the phone, where a row's own button would only be in the way.
    private var selecting: Bool {
        #if os(iOS)
        editMode.isEditing
        #else
        false
        #endif
    }

    /// The list's words without a card, in the list's order.
    fileprivate var unkept: [DictionaryEntry] {
        JLPTCoverage.unkept(listed ?? [], entries: keptEntries, words: keptWords)
    }

    @ViewBuilder private func list(_ shown: [DictionaryEntry]) -> some View {
        List(selection: $picked) {
            if listed == nil {
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else if unkept.isEmpty {
                Text("Every word of this level has a card.", bundle: .module)
                    .foregroundStyle(.secondary)
            } else {
                Section {
                    if shown.isEmpty {
                        Text("No matches.", bundle: .module)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(shown) { entry in
                        row(entry).tag(entry.id)
                    }
                } footer: {
                    Text(
                        // swiftlint:disable:next line_length
                        "A word kept waits for a lesson, asked by the word alone until it has a sentence: one met on a page, or one added on its card.",
                        bundle: .module)
                }
            }
        }
        .picking(self, shown)
    }

    /// A word on two lines, with its button to keep it; on the phone, a link to its entry
    /// while not selecting.
    @ViewBuilder private func row(_ entry: DictionaryEntry) -> some View {
        let label = HStack(spacing: 12) {
            EntryRow(entry: entry)
            if !selecting {
                Button {
                    keep([entry])
                } label: {
                    Label {
                        Text("Keep", bundle: .module)
                    } icon: {
                        Image(systemName: "plus.rectangle.on.rectangle")
                    }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help(Text("Keep", bundle: .module))
            }
        }
        #if os(iOS)
        if selecting {
            label
        } else {
            NavigationLink(value: entry) { label }
        }
        #else
        label
        #endif
    }

    /// The words kept, each a waiting card with no sentence, filed under the collection Keep
    /// files under; one write for all.
    fileprivate func keep(_ entries: [DictionaryEntry]) {
        let words = entries.map {
            NewWord(
                headword: $0.headword,
                reading: Cards.filedReading(headword: $0.headword, reading: $0.hiraganaReading),
                entryID: $0.id)
        }
        let kept = Cards.write {
            try Cards.store?.keep(words, at: Date(), collection: Cards.currentCollectionID())
        }
        if kept != nil { beat = .next(.kept, after: beat) }
        withAnimation {
            picked = []
            reloadKept()
        }
    }

    private func reloadKept() {
        let cards = Cards.store?.cards() ?? []
        keptEntries = Set(cards.compactMap(\.entryID))
        keptWords = Set(cards.map(\.wordKey))
    }
}

extension View {
    /// The picking of several rows: on the phone *Select* in the toolbar; on the Mac the
    /// menu over the rows picked, and a double click or Return opening the word over the list.
    @ViewBuilder fileprivate func picking(_ view: JLPTUnkeptView, _ shown: [DictionaryEntry])
        -> some View
    {
        #if os(iOS)
        environment(\.editMode, view.$editMode)
            .toolbar {
                if !view.unkept.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            withAnimation {
                                view.editMode = view.editMode.isEditing ? .inactive : .active
                                view.picked = []
                            }
                        } label: {
                            if view.editMode.isEditing {
                                Text("Done", bundle: .module)
                            } else {
                                Text("Select", bundle: .module)
                            }
                        }
                    }
                }
            }
        #else
        contextMenu(forSelectionType: Int.self) { ids in
            Button {
                view.keep(shown.filter { ids.contains($0.id) })
            } label: {
                Text("Keep", bundle: .module)
            }
        } primaryAction: { ids in
            view.opened = ids.count == 1 ? shown.first { ids.contains($0.id) } : nil
        }
        .sheet(item: view.$opened) { entry in
            EntrySheet(entry: entry)
                .sheetSize(width: 560, height: 700)
        }
        #endif
    }
}

#if os(macOS)
/// A word over the list it was picked from, with Done.
private struct EntrySheet: View {
    let entry: DictionaryEntry
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            EntryView(entry: entry)
                .appDestinations()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button {
                            dismiss()
                        } label: {
                            Text("Done", bundle: .module)
                        }
                    }
                }
        }
    }
}
#endif
