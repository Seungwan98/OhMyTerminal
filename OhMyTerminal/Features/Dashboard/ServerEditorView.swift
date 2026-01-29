//
//  ServerEditorView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

struct ServerEditorView: View {
    @Environment(\.dismiss) var dismiss
    @State var profile: ServerProfile
    var onSave: (ServerProfile) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Display Info") {
                    TextField("Name", text: $profile.name)
                }
                
                Section("Connection") {
                    TextField("Host (IP/Domain)", text: $profile.host)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    
                    TextField("Port", value: $profile.port, format: .number)
                        .keyboardType(.numberPad)
                }
                
                Section("Credentials") {
                    TextField("Username", text: $profile.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    
                    SecureField("Password", text: Binding(
                        get: { profile.password ?? "" },
                        set: { profile.password = $0.isEmpty ? nil : $0 }
                    ))
                }
                
                Section("Advanced") {
                    // Placeholder for SSH Key selection
                    Text("SSH Key Auth (Coming Soon)")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(profile.name.isEmpty ? "New Server" : "Edit Server")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(profile)
                        dismiss()
                    }
                    .disabled(profile.host.isEmpty || profile.username.isEmpty)
                }
            }
        }
    }
}
