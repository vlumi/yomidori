import SwiftUI
import YomidoriCore

/// The way out of a review or a practice while questions are still up: the sitting's
/// summary so far, the questions left still due.
struct StopButton: View {
    let practicing: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label {
                practicing
                    ? Text("Stop practicing", bundle: .module)
                    : Text("Stop reviewing", bundle: .module)
            } icon: {
                Image(systemName: "xmark")
            }
        }
        .help(Text("Stop here and see what was done", bundle: .module))
    }
}

/// A button's title with its icon, the icon dropped when the two don't fit on one line.
struct FittingLabel: View {
    let title: Text
    let symbol: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Label {
                title
            } icon: {
                Image(systemName: symbol)
            }
            .lineLimit(1)
            title.lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}

/// The question's room: a scroll view on a phone, so a long sentence shows whole over the
/// answer at the bottom; on a Mac the question as it is, the answer following it — a
/// scroll view sized to its content there scrolled the window's sidebar out of sight the
/// moment the answer's field took focus.
struct QuestionRoom<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        #if os(macOS)
        content()
        #else
        ScrollView { content() }.scrollBounceBehavior(.basedOnSize)
        #endif
    }
}

/// The question's tag with its own rank, small, a word when it is a repeat, and how many
/// remain.
struct ReviewTagRow: View {
    let item: ReviewItem
    let isRepeat: Bool
    let remaining: Int

    var body: some View {
        HStack(spacing: 8) {
            QuestionTag(question: item.question)
            // The question's own rank, small: an old word to know or a new one.
            RankMark(rank: item.card.rank(for: item.question), size: 20)
                .accessibilityLabel(RankName.text(for: item.card.rank(for: item.question)))
            if isRepeat {
                // A repeat, said in a word beside the tag rather than a banner over the
                // word that pushed it down the page.
                Label {
                    Text("Once more", bundle: .module)
                } icon: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                .accessibilityLabel(
                    Text(
                        "Once more, to get it right. This one no longer counts.",
                        bundle: .module))
            }
            Spacer()
            // How many remain, as plain as the tag: the number is what the eye wants.
            Text("\(remaining) remaining", bundle: .module)
                .font(.title3.weight(.semibold).monospacedDigit())
        }
    }
}
