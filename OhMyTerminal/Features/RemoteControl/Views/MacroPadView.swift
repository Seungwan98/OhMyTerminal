//
//  MacroPadView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

struct MacroPadView: View {
    @ObservedObject var viewModel: RemoteSessionViewModel
    @State private var editingMacro: MacroItem?
    @State private var isShowingEditor = false
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.macros) { macro in
                    MacroButton(title: macro.title, icon: macro.iconName) {
                        viewModel.runMacro(macro)
                    }
                    .contextMenu {
                        Button("Edit") {
                            editingMacro = macro
                        }
                        Button("Delete", role: .destructive) {
                            if let index = viewModel.macros.firstIndex(of: macro) {
                                viewModel.deleteMacro(at: IndexSet(integer: index))
                            }
                        }
                    }
                }
                
                Button(action: {
                    editingMacro = MacroItem(title: "", command: "", iconName: "star")
                }) {
                    VStack {
                        Image(systemName: "plus")
                            .font(.largeTitle)
                            .frame(height: 40)
                        Text("Add Macro")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(12)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .sheet(item: $editingMacro) { macro in
            MacroEditorView(macro: macro) { newMacro in
                viewModel.saveMacro(newMacro)
            }
        }
    }
}

struct MacroButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon)
                    .font(.largeTitle)
                    .frame(height: 40)
                Text(title)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(12)
        }
    }
}
