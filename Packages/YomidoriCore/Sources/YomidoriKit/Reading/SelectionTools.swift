import SwiftUI

/// Over the selected words: the sentence spoken, and the selection let go. On a printed
/// page there is seldom a bare spot to tap beside the word, and a tap on the next word
/// opens the menu, so the drawer has the letting go too, beside the page's own button.
struct SelectionTools: View {
    let sentence: String
    let clear: () -> Void

    var body: some View {
        HStack {
            if !sentence.isEmpty {
                SpeakButton(text: sentence)
            }
            Spacer()
            Button(action: clear) {
                Label {
                    Text("Clear the selection", bundle: .module)
                } icon: {
                    Image(systemName: "xmark")
                }
            }
            .labelStyle(.iconOnly)
            .help(Text("Clear the selection", bundle: .module))
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}
