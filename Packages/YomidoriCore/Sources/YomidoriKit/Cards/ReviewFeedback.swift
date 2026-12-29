import SwiftUI
import YomidoriCore

/// What an answer is felt and seen as, beyond the next question coming up: a haptic for
/// each answer, and for a question that went up a rank a flash of the new rank's color at
/// the screen's edges and a badge naming it, which fades as the next question settles. A
/// slip has nothing of its own; the summary says it.
struct ReviewFeedback: Equatable {
    private(set) var beat: HapticBeat?
    private(set) var promotion: Promotion?

    struct Promotion: Equatable {
        let rank: Rank
        let count: Int
    }

    mutating func play(_ haptic: Haptic) {
        beat = .next(haptic, after: beat)
    }

    mutating func promote(to rank: Rank) {
        play(.promoted)
        promotion = Promotion(rank: rank, count: (promotion?.count ?? 0) + 1)
    }
}

extension View {
    func reviewFeedback(_ feedback: ReviewFeedback) -> some View {
        modifier(ReviewFeedbackView(feedback: feedback))
    }
}

private struct ReviewFeedbackView: ViewModifier {
    let feedback: ReviewFeedback
    @State private var flash: Rank?
    @State private var badge: Rank?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .haptics(feedback.beat)
            .overlay {
                if let flash {
                    Rectangle()
                        .strokeBorder(flash.color, lineWidth: 10)
                        .blur(radius: 12)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .overlay(alignment: .top) {
                if let badge {
                    PromotionBadge(rank: badge)
                        .padding(.top, 6)
                        .allowsHitTesting(false)
                        .transition(
                            reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                }
            }
            .task(id: feedback.promotion) {
                guard let promotion = feedback.promotion else { return }
                AccessibilityNotification.Announcement(
                    String(
                        localized: "Up to \(RankName.string(for: promotion.rank))",
                        bundle: .module)
                ).post()
                withAnimation(.easeIn(duration: 0.12)) {
                    flash = promotion.rank
                    badge = promotion.rank
                }
                try? await Task.sleep(for: .milliseconds(250))
                withAnimation(.easeOut(duration: 0.6)) { flash = nil }
                try? await Task.sleep(for: .milliseconds(1300))
                withAnimation(.easeOut(duration: 0.4)) { badge = nil }
            }
    }
}

/// The rank a question went up to, in a capsule edged in its color: ▲ ④ Flying.
private struct PromotionBadge: View {
    let rank: Rank

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "arrowtriangle.up.fill")
                .font(.caption)
                .foregroundStyle(rank.color)
            RankMark(rank: rank, size: 20)
            RankName(rank: rank)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(rank.color, lineWidth: 1.5))
        .accessibilityHidden(true)
    }
}
