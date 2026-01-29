//
//  MacroEditorView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

struct MacroEditorView: View {
    @Environment(\.dismiss) var dismiss
    @State var macro: MacroItem
    var onSave: (MacroItem) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    TextField("Title", text: $macro.title)
                    HStack {
                        Text("Icon System Name")
                        Spacer()
                        TextField("Icon", text: $macro.iconName)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Preview")
                        Spacer()
                        Image(systemName: macro.iconName)
                    }
                }
                
                Section("Action") {
                    Toggle("Is AppleScript", isOn: $macro.isAppleScript)
                    TextEditor(text: $macro.command)
                        .frame(minHeight: 100)
                        .font(.system(.body, design: .monospaced))
                }
            }
            .navigationTitle(macro.title.isEmpty ? "New Macro" : "Edit Macro")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(macro)
                        dismiss()
                    }
                }
            }
        }
    }
}
