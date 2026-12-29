import SwiftUI
import YomidoriCore

/// When the card came and last changed, and how each question has gone: its rank, which
/// climbs on its own, its answers, when it is next asked and what its next rank takes.
struct CardFacts: View {
    let card: Card

    var body: some View {
        Section {
            LabeledContent {
                HStack(spacing: 6) {
                    RankMark(rank: card.rank)
                    RankName(rank: card.rank)
                }
            } label: {
                Text("Rank", bundle: .module)
            }
            LabeledContent {
                Text(card.created, format: .dateTime.year().month().day())
            } label: {
                Text("Added", bundle: .module)
            }
            LabeledContent {
                Text(card.modified, format: .dateTime.year().month().day())
            } label: {
                Text("Modified", bundle: .module)
            }
            QuestionTable(card: card)
        } footer: {
            if card.rank >= .hatchling {
                Text(
                    "Next rank: the right answers on time it takes, and the day of the last.",
                    bundle: .module)
            }
        }
        .font(.callout)
    }
}

/// The question's mark and its name, as a row's label.
struct QuestionName: View {
    let question: Question

    var body: some View {
        HStack(spacing: 6) {
            QuestionMark(question: question)
            Text(verbatim: question.name)
        }
    }
}

/// "Due now" once the date has come, else the time until it, as the clock counts it.
struct NextReview: View {
    let due: Date

    var body: some View {
        if due <= Date() {
            Text("Due now", bundle: .module)
        } else {
            Text("Next in \(due, style: .relative)", bundle: .module)
        }
    }
}
