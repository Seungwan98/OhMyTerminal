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
    @ObservedObject var viewModel: RemoteSessionViewModel

    func makeUIView(context: Context) -> SwiftTerm.TerminalView {
        let tv = SwiftTerm.TerminalView(frame: .zero)
        tv.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        tv.nativeBackgroundColor = .black
        tv.nativeForegroundColor = .green
        tv.terminalDelegate = context.coordinator
        context.coordinator.terminalView = tv

        viewModel.terminalDataHandler = { [weak tv] bytes in
            tv?.feed(byteArray: ArraySlice(bytes))
        }

        return tv
    }

    func updateUIView(_ uiView: SwiftTerm.TerminalView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    class Coordinator: TerminalViewDelegate {
        weak var terminalView: SwiftTerm.TerminalView?
        let viewModel: RemoteSessionViewModel

        init(viewModel: RemoteSessionViewModel) {
            self.viewModel = viewModel
        }

        func send(source: SwiftTerm.TerminalView, data: ArraySlice<UInt8>) {
            viewModel.sendToShell(Array(data))
        }

        func sizeChanged(source: SwiftTerm.TerminalView, newCols: Int, newRows: Int) {
            viewModel.resizeShell(cols: newCols, rows: newRows)
        }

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
    @ObservedObject var viewModel: RemoteSessionViewModel

    var body: some View {
        VStack {
            Text("Terminal Emulator")
                .font(.headline)
            Text("Please add 'SwiftTerm' package to enable the full terminal.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#endif
