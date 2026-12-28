//
//  ContentView.swift
//  ParsePush
//
//  Created by Thomas Kollbach on 26.01.26.
//

import SwiftUI

struct ContentView: View {
    /// Raw values are persisted in `selectedTab`; don't renumber them.
    private enum AppTab: Int {
        case status
        case templates
        case servers
    }

    let store: ParseServerStore
    let templateStore: PushTemplateStore
    @AppStorage("selectedTab") private var selectedTab = AppTab.status
    @State private var isPresentingInitialConfiguration = false
    @State private var initialAPIKey = ""

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Status", systemImage: "bell.badge", value: AppTab.status) {
                PushStatusView(store: store)
            }

            Tab("Templates", systemImage: "doc.on.doc", value: AppTab.templates) {
                PushView(templateStore: templateStore)
            }

            Tab("Servers", systemImage: "server.rack", value: AppTab.servers) {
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
