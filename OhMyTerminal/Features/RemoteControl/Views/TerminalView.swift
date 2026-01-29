//
//  TerminalView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

#if canImport(SwiftTerm)
import SwiftTerm

struct TerminalView: UIViewRepresentable {
    @Binding var text: String
    // We would pass the actual SSH client here to pipe data
    // var sshClient: SSHClientProtocol
    
    func makeUIView(context: Context) -> TerminalView {
        let terminalView = TerminalView()
        terminalView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        terminalView.backgroundColor = .black
        terminalView.delegate = context.coordinator
        return terminalView
    }
    
    func updateUIView(_ uiView: TerminalView, context: Context) {
        // Handle updates
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: TerminalViewDelegate {
        var parent: TerminalView
        
        init(_ parent: TerminalView) {
            self.parent = parent
        }
        
        func send(source: TerminalView, data: ArraySlice<UInt8>) {
            // Forward data to SSH
            // parent.sshClient.write(data)
        }
        
        func sizeChanged(source: TerminalView, newCols: Int, newRows: Int) {
            // parent.sshClient.resize(cols: newCols, rows: newRows)
        }
        
        func setTerminalTitle(source: TerminalView, title: String) {}
        func hostCurrentDirectory(source: TerminalView, directory: String?) {}
    }
}

#else

// Fallback if SwiftTerm is not installed yet
struct TerminalView: View {
    @Binding var text: String
    
    var body: some View {
        VStack {
            Text("Terminal Emulator")
                .font(.headline)
            Text("Please add 'SwiftTerm' package to enable the full terminal.")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            ScrollView {
                Text(text)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(Color.black)
            .foregroundStyle(.green)
        }
    }
}

#endif
