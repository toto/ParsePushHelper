//
//  PlatformModifiers.swift
//  ParsePush
//

import SwiftUI

// MARK: - TextCapitalization

/// Automatic capitalization for text fields. Has no effect on macOS.
enum TextCapitalization {
    case never
    case words
    case sentences
}

// MARK: - Platform-specific modifiers

extension View {
    /// Sets the software keyboard's automatic capitalization where the platform has one.
    func textInput(capitalization: TextCapitalization) -> some View {
        #if os(macOS)
        self
        #else
        let value: TextInputAutocapitalization = switch capitalization {
        case .never: .never
        case .words: .words
        case .sentences: .sentences
        }
        return textInputAutocapitalization(value)
        #endif
    }

    /// Configures a text field for entering a URL.
    func urlInput() -> some View {
        #if os(macOS)
        autocorrectionDisabled()
        #else
        textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.URL)
        #endif
    }

    /// Uses the inset grouped list style on iOS and the inset style on macOS.
    func insetGroupedListStyle() -> some View {
        #if os(macOS)
        listStyle(.inset)
        #else
        listStyle(.insetGrouped)
        #endif
    }

    /// Shows the navigation title inline on iOS. macOS has no large titles.
    func inlineNavigationTitle() -> some View {
        #if os(macOS)
        self
        #else
        navigationBarTitleDisplayMode(.inline)
        #endif
    }

    /// Lets people quit the Mac app while this sheet is open.
    func allowsQuitWhilePresented() -> some View {
        #if os(macOS)
        presentationPreventsAppTermination(false)
        #else
        self
        #endif
    }
}
