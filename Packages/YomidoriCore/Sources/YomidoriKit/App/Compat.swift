import Foundation
import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

extension View {
    func clearNavigationBar() -> some View {
        #if os(iOS)
        toolbarBackground(.hidden, for: .navigationBar)
        #else
        self
        #endif
    }

    func navigationBarTitleDisplayModeInline() -> some View {
        #if os(iOS)
        navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}

extension View {
    /// The bar collapses into its compact pill when the content scrolls down.
    func minimizingTabBarOnScroll() -> some View {
        #if os(iOS)
        tabBarMinimizeBehavior(.onScrollDown)
        #else
        self
        #endif
    }
}

extension View {
    /// The phone's search field, the system's in the navigation bar; the Mac's is the
    /// dictionary column's own, so nothing here.
    func phoneSearchField(
        text: Binding<String>, focused: FocusState<Bool>.Binding,
        selection: Binding<TextSelection?>
    ) -> some View {
        #if os(iOS)
        searchable(text: text, prompt: Text("Kana, kanji, or English", bundle: .module))
            .searchFocused(focused)
            .searchSelection(selection)
        #else
        self
        #endif
    }

    /// Room under a list for the phone's search bar while it floats over the keyboard: the
    /// list clears the keyboard on its own, but not the bar above it, so the last row
    /// sprang back under the bar. Nothing on the Mac, whose field is in the column.
    func phoneSearchBarMargin(_ searching: Bool) -> some View {
        #if os(iOS)
        contentMargins(.bottom, searching ? 64 : 0, for: .scrollContent)
        #else
        self
        #endif
    }

    /// A split held to the width it is given: left to itself, a split of the Mac's reports
    /// the width its columns would like, and a window narrower than that is not what it
    /// is laid out to; the content overflows and the sections' sidebar is clipped.
    func fittingWindow() -> some View {
        GeometryReader { geometry in
            frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    /// A reading width: at most 640 points, centered, so a sentence in a wide window reads
    /// as on a page; no narrower than the phone.
    func readingWidth() -> some View {
        frame(maxWidth: 640).frame(maxWidth: .infinity)
    }

    /// A scroll view kept within the safe area's sides. A scroll view runs under a side
    /// inset and shows what scrolls there: on the iPhone Duo folded, the system's column
    /// beside the screen showed the next page of a pager through it. The mask is laid out
    /// at the safe area's size from the scroll view's leading edge, so it is moved in by
    /// the leading inset to cover the safe area exactly.
    func clippedToSafeSides() -> some View {
        GeometryReader { geometry in
            mask { Rectangle().offset(x: geometry.safeAreaInsets.leading) }
        }
    }

    /// A sheet's size on the Mac, where detents mean nothing and a sheet is as big as its
    /// content; nothing on the phone, whose sheets have their detents.
    func sheetSize(width: CGFloat, height: CGFloat) -> some View {
        #if os(macOS)
        frame(width: width, height: height)
        #else
        self
        #endif
    }

    /// A settings form as the Mac lays one out, grouped and scrolling; the phone's list is
    /// its own.
    func settingsFormStyle() -> some View {
        #if os(macOS)
        formStyle(.grouped)
        #else
        self
        #endif
    }
}

/// Which kind of device this is, for the words that name it: a phone has a back to tap and
/// a hand that holds it, an iPad neither, a Mac no camera.
enum Device {
    @MainActor static var isPad: Bool {
        #if canImport(UIKit)
        UIDevice.current.userInterfaceIdiom == .pad
        #else
        false
        #endif
    }
}

/// The system's pasteboard, whichever the platform has, so views stay free of `#if`.
enum Clipboard {
    static func copy(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }

    /// What is on the pasteboard, as providers; reading it is the reader's doing, a paste.
    /// The Mac's Read screen reads its own pasteboard, and has no use for this.
    static var providers: [NSItemProvider] {
        #if canImport(UIKit)
        UIPasteboard.general.itemProviders
        #else
        []
        #endif
    }

    static var string: String? {
        #if canImport(UIKit)
        UIPasteboard.general.string
        #elseif canImport(AppKit)
        NSPasteboard.general.string(forType: .string)
        #endif
    }
}

/// Work that must not land inside the view update it was asked from: a published value
/// changed while SwiftUI updates the view that publishes it is a warning at best and a
/// dropped change at worst (a selection set from elsewhere, a zoom reported from a layout
/// pass, a text replaced). Run on the main queue's next turn, after the update.
func afterViewUpdate(_ work: @escaping @MainActor () -> Void) {
    DispatchQueue.main.async(execute: work)
}
