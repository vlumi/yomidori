import SwiftUI
import YomidoriCore

/// The split's detail column, on the Mac and the iPad: the card picked, or what is done to
/// several, and the selection kept steady while the stack over it pops.
extension CardsView {
    /// What the detail shows: the cards picked — or, for the one frame in which a pop has
    /// emptied the selection and the stack has not yet said so, the cards picked before,
    /// so the card stays put, scrolled as it was, rather than going and coming back.
    private var shownSelection: Set<UUID> {
        picked.isEmpty && detailPath.isEmpty && detailDepth > 0 ? pickedBefore : picked
    }

    /// The one card picked, what is done to several, or a word to pick one.
    @ViewBuilder var detail: some View {
        let picked = shownSelection
        if picked.count == 1, let card = cards.first(where: { picked.contains($0.id) }) {
            CardView(card: card).id(card.id).columnTitle()
        } else if picked.count > 1 {
            CardsBatch(picked: $picked, cards: cards, collections: collections)
                .frame(maxWidth: 360)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Text("Select a card.", bundle: .module)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// A card chosen: the stack shows it, over whatever was pushed. A selection emptied by
    /// the stack's own pop — the path already empty, its last word still a depth — is the
    /// reader's card still, and stays.
    func cardChosen(from old: Set<UUID>, to new: Set<UUID>) {
        if new.isEmpty, !old.isEmpty, detailPath.isEmpty, detailDepth > 0 {
            picked = old
            return
        }
        pickedBefore = new
        detailPath = NavigationPath()
    }
}
