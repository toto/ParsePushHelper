//
//  ConfigurationView.swift
//  ParsePush
//
//  Created by Thomas Kollbach on 26.01.26.
//

import SwiftUI

/// Identifiable wrapper for the server form: a new server, or an existing one with its API key.
private struct ServerFormItem: Identifiable {
    let id = UUID()
    var configuration: ParseServerConfiguration?
    var apiKey = ""
}

struct ConfigurationView: View {
    let store: ParseServerStore
    @State private var formItem: ServerFormItem?
    @State private var pendingDeleteIDs: [ParseServerConfiguration.ID]?

    var body: some View {
        NavigationStack {
            List {
                if store.configurations.isEmpty {
                    ContentUnavailableView(
                        "No Parse Servers",
                        systemImage: "server.rack",
                        description: Text("Add a Parse Server configuration to get started.")
                    )
                } else {
                    ForEach(store.configurations) { configuration in
                        Button {
                            formItem = ServerFormItem(
                                configuration: configuration,
                                apiKey: store.apiKey(for: configuration) ?? ""
                            )
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(configuration.name)
                                    .font(.headline)
                                Text(configuration.serverURL.absoluteString)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                pendingDeleteIDs = [configuration.id]
                            }
                        }
                    }
                    .onDelete(perform: requestDelete)
                    .onMove(perform: store.move(from:to:))
                }
            }
            .navigationTitle("Servers")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add", systemImage: "plus") {
                        formItem = ServerFormItem()
                    }
                }
                #if !os(macOS)
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                #endif
            }
        }
        .confirmationDialog(
            deleteConfirmationTitle,
            item: $pendingDeleteIDs
        ) { ids in
            Button("Delete", role: .destructive) {
                store.delete(ids: ids)
            }
            Button("Cancel", role: .cancel) {}
        } message: { ids in
            Text(deleteConfirmationMessage(for: ids))
        }
        .sheet(item: $formItem) { item in
            ParseServerConfigurationFormView(
                existingConfiguration: item.configuration,
                existingAPIKey: item.apiKey,
                isCancellationAllowed: !store.configurations.isEmpty,
                onSave: { configuration, apiKey in
                    if item.configuration == nil {
                        store.add(configuration, apiKey: apiKey)
                    } else {
                        store.update(configuration, apiKey: apiKey)
                    }
                    formItem = nil
                },
                onCancel: {
                    formItem = nil
                }
            )
            .interactiveDismissDisabled(store.configurations.isEmpty)
        }
    }

    private var deleteConfirmationTitle: String {
        (pendingDeleteIDs?.count ?? 1) == 1 ? "Delete Parse Server?" : "Delete Parse Servers?"
    }

    private func deleteConfirmationMessage(for ids: [ParseServerConfiguration.ID]) -> String {
        if ids.count == 1, let configuration = store.configurations.first(where: { $0.id == ids[0] }) {
            return "This will remove “\(configuration.name)” from this device."
        }
        return "This will remove \(ids.count) servers from this device."
    }

    private func requestDelete(at offsets: IndexSet) {
        let ids: [UUID] = offsets.compactMap { index in
            guard store.configurations.indices.contains(index) else {
                return nil
            }
            return store.configurations[index].id
        }
        pendingDeleteIDs = ids.isEmpty ? nil : ids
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
//    ConfigurationView(store: store)
//}
