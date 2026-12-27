//
//  ContentView.swift
//  ParsePush
//
//  Created by Thomas Kollbach on 26.01.26.
//

import SwiftUI

struct ContentView: View {
    let store: ParseServerStore
    let templateStore: PushTemplateStore
    @State private var isPresentingInitialConfiguration = false
    @State private var initialAPIKey = ""

    var body: some View {
        TabView {
            Tab("Templates", systemImage: "doc.on.doc") {
                PushView(templateStore: templateStore)
            }

            Tab("Servers", systemImage: "server.rack") {
                ConfigurationView(store: store)
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .sheet(isPresented: $isPresentingInitialConfiguration) {
            ParseServerConfigurationFormView(
                existingConfiguration: nil,
                existingAPIKey: initialAPIKey,
                isCancellationAllowed: false,
                onSave: { configuration, apiKey in
                    store.add(configuration, apiKey: apiKey)
                    initialAPIKey = ""
                    isPresentingInitialConfiguration = false
                },
                onCancel: {
                    initialAPIKey = ""
                    isPresentingInitialConfiguration = false
                }
            )
            .interactiveDismissDisabled(true)
            .allowsQuitWhilePresented()
        }
        .task {
            if store.configurations.isEmpty {
                isPresentingInitialConfiguration = true
            }
        }
        .onChange(of: store.configurations) { _, newValue in
            if newValue.isEmpty {
                isPresentingInitialConfiguration = true
            }
        }
    }
}

//#Preview {
//    let previewDefaults = UserDefaults(suiteName: "ParsePushPreview")
//    previewDefaults?.removePersistentDomain(forName: "ParsePushPreview")
//    let store = ParseServerStore(userDefaults: previewDefaults ?? .standard, keychain: KeychainStore())
//    if let url = URL(string: "https://api.example.com/parse") {
//        store.add(
//            ParseServerConfiguration(name: "Production", serverURL: url, appID: "APP123"),
//            apiKey: "preview-api-key"
//        )
//    }
//    ContentView(store: store)
//}
