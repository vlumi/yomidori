import SwiftUI

/// What the phone feels like for each thing that happens, all under the Haptics switch in
/// Settings: a light tap for a right answer, a warning for a wrong one, success for a word
/// that went up a rank and for a review done, a firm tap for a word kept as a new card and
/// a light one for a sentence added to a card.
enum Haptic: Equatable, Sendable {
    case right
    case wrong
    case promoted
    case done
    case kept
    case added

    var feedback: SensoryFeedback {
        switch self {
        case .right, .added: return .impact(weight: .light)
        case .wrong: return .warning
        case .promoted, .done: return .success
        case .kept: return .impact(weight: .medium)
        }
    }
}

/// One haptic played, told apart from the last by its count, so the same one twice in a row
/// plays twice.
struct HapticBeat: Equatable, Sendable {
    let haptic: Haptic
    let count: Int

    /// The next beat after `last`.
    static func next(_ haptic: Haptic, after last: HapticBeat?) -> HapticBeat {
        HapticBeat(haptic: haptic, count: (last?.count ?? 0) + 1)
    }
}

extension View {
    /// Plays each new beat, unless the reader turned haptics off.
    func haptics(_ beat: HapticBeat?) -> some View {
        modifier(HapticPlayer(beat: beat))
    }
}

private struct HapticPlayer: ViewModifier {
    let beat: HapticBeat?
    @AppStorage(SettingsKey.haptics) private var on = true

    func body(content: Content) -> some View {
        content.sensoryFeedback(trigger: beat) { _, new in
            on ? new?.haptic.feedback : nil
        }
    }
}
