import SwiftUI
import YomidoriCore

/// Keep, said in a word, for a word with no card; for one with a card, its rank as a dot
/// that opens the card, and beside it, while the sentence at hand is not on the card yet,
/// a button that adds it. So a row says which it is: a new word, a sentence more for a card,
/// or nothing left to do; and a card just kept opens from the same row.
struct KeepButton: View {
    /// The word has a card.
    let kept: Bool
    /// What is at hand is on the card already (or there is nothing at hand to add).
    var added = true
    let canKeep: Bool
    /// The card's rank, for its dot; an egg until known.
    var rank: Rank?
    let keep: () -> Void
    var open: (() -> Void)?
    /// A firm tap for a new card, a light one for a sentence added.
    @State private var beat: HapticBeat?

    var body: some View {
        buttons.haptics(beat)
    }

    @ViewBuilder private var buttons: some View {
        if kept {
            HStack(spacing: 8) {
                if !added, canKeep {
                    Button(action: { play(.added) }) {
                        Label {
                            Text("Sentence", bundle: .module)
                        } icon: {
                            Image(systemName: "text.badge.plus")
                        }
                    }
                    .labelStyle(.titleAndIcon)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .accessibilityLabel(Text("Add this sentence to its card", bundle: .module))
                    .help(Text("Add this sentence to its card", bundle: .module))
                }
                let rank = rank ?? .egg
                Button {
                    open?()
                } label: {
                    RankMark(rank: rank, size: 24)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(
                    Text("Open its card, \(RankName.text(for: rank))", bundle: .module)
                )
                .help(Text("Open its card, \(RankName.text(for: rank))", bundle: .module))
                .disabled(open == nil)
            }
        } else if canKeep {
            Button(action: { play(.kept) }) {
                Label {
                    Text("Keep", bundle: .module)
                } icon: {
                    Image(systemName: "plus.rectangle.on.rectangle")
                }
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.bordered)
            .controlSize(.small)
            .accessibilityLabel(Text("Keep as a new card", bundle: .module))
            .help(Text("Keep as a new card", bundle: .module))
        }
    }

    private func play(_ haptic: Haptic) {
        beat = .next(haptic, after: beat)
        keep()
    }
}

/// A card over whatever screen opened it, with Done.
struct CardSheet: View {
    let card: Card
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            CardView(card: card)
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
