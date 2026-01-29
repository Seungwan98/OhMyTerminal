//
//  DashboardView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var isShowingAddSheet = false
    @State private var editingProfile: ServerProfile?
    
    var body: some View {
        NavigationStack {
            List {
                Section("Saved Servers") {
                    ForEach(viewModel.savedProfiles) { profile in
                        NavigationLink(value: profile) {
                            HStack {
                                Image(systemName: Constants.Icons.ssh)
                                    .foregroundStyle(.blue)
                                VStack(alignment: .leading) {
                                    Text(profile.name)
                                        .font(.headline)
                                    Text("\(profile.username)@\(profile.host)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button("Edit") {
                                editingProfile = profile
                            }
                            .tint(.orange)
                        }
                    }
                    .onDelete(perform: viewModel.deleteProfile)
                }
            }
            .navigationTitle("OhMyTerminal")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gear")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        editingProfile = ServerProfile(name: "", host: "", username: "")
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationDestination(for: ServerProfile.self) { profile in
                RemoteSessionView(profile: profile)
            }
            .sheet(item: $editingProfile) { profile in
                ServerEditorView(profile: profile) { newProfile in
                    viewModel.addProfile(newProfile)
                }
            }
        }
    }
}
