//
//  TerminalView.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import SwiftUI

#if canImport(SwiftTerm)
import SwiftTerm

struct TerminalContainerView: UIViewRepresentable {
    @Binding var text: String

    func makeUIView(context: Context) -> SwiftTerm.TerminalView {
        let tv = SwiftTerm.TerminalView(frame: .zero)
        tv.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        tv.nativeBackgroundColor = .black
        tv.terminalDelegate = context.coordinator
        return tv
    }

    func updateUIView(_ uiView: SwiftTerm.TerminalView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: TerminalViewDelegate {
        var parent: TerminalContainerView

        init(_ parent: TerminalContainerView) {
            self.parent = parent
        }

        func send(source: SwiftTerm.TerminalView, data: ArraySlice<UInt8>) {}
        func sizeChanged(source: SwiftTerm.TerminalView, newCols: Int, newRows: Int) {}
        func setTerminalTitle(source: SwiftTerm.TerminalView, title: String) {}
        func hostCurrentDirectoryUpdate(source: SwiftTerm.TerminalView, directory: String?) {}
        func scrolled(source: SwiftTerm.TerminalView, position: Double) {}
        func requestOpenLink(source: SwiftTerm.TerminalView, link: String, params: [String: String]) {}
        func clipboardCopy(source: SwiftTerm.TerminalView, content: Data) {}
        func rangeChanged(source: SwiftTerm.TerminalView, startY: Int, endY: Int) {}
    }
}

typealias TerminalView = TerminalContainerView

#else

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
