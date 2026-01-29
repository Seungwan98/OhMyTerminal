//
//  RemoteSessionView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

struct RemoteSessionView: View {
    @StateObject private var viewModel: RemoteSessionViewModel
    @State private var selectedTab = 0
    
    init(profile: ServerProfile) {
        _viewModel = StateObject(wrappedValue: RemoteSessionViewModel(profile: profile))
    }
    
    var body: some View {
        VStack {
            if viewModel.isConnecting {
                ProgressView("Connecting to \(viewModel.profile.host)...")
            } else {
                TabView(selection: $selectedTab) {
                    TerminalView(text: $viewModel.outputLog)
                        .tabItem {
                            Label("Terminal", systemImage: Constants.Icons.terminal)
                        }
                        .tag(0)
                    
                    MacroPadView(viewModel: viewModel)
                        .tabItem {
                            Label("Macros", systemImage: Constants.Icons.macro)
                        }
                        .tag(1)
                    
                    Text("Screen Sharing (Coming Soon)")
                        .tabItem {
                            Label("Screen", systemImage: Constants.Icons.screen)
                        }
                        .tag(2)
                }
            }
        }
        .onAppear {
            viewModel.connect()
        }
        .navigationTitle(viewModel.profile.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
