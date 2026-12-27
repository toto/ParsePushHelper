//
//  ParsePushApp.swift
//  ParsePush
//
//  Created by Thomas Kollbach on 26.01.26.
//

import SwiftUI

@main
struct ParsePushApp: App {
    // Owned by the app so that every window shares the same stores.
    @State private var serverStore = ParseServerStore(keychain: KeychainStore())
    @State private var templateStore = PushTemplateStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: serverStore, templateStore: templateStore)
        }
    }
}
