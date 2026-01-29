//
//  SettingsView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        Form {
            Section("General") {
                Toggle("Connect Automatically", isOn: .constant(false))
                Toggle("Keep Awake", isOn: .constant(true))
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0 (Alpha)")
                        .foregroundStyle(.secondary)
                }
                Link("OhMyTerminal GitHub", destination: URL(string: "https://github.com/seungwan/OhMyTerminal")!)
            }
        }
        .navigationTitle("Settings")
    }
}
