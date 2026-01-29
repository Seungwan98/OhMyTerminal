//
//  RemoteSessionViewModel.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation
import Combine

class RemoteSessionViewModel: ObservableObject {
    let profile: ServerProfile

    @Published var sshClient: any SSHClientProtocol
    @Published var outputLog: String = ""
    @Published var isConnecting: Bool = false
    @Published var errorMessage: String?
    @Published var macros: [MacroItem] = []
    @Published var isShellReady: Bool = false

    var terminalDataHandler: (([UInt8]) -> Void)?

    init(profile: ServerProfile) {
        self.profile = profile
        self.sshClient = CitadelSSHClient()
        loadMacros()
    }
    
    private func loadMacros() {
        if let data = UserDefaults.standard.data(forKey: "macros_\(profile.id)"),
           let decoded = try? JSONDecoder().decode([MacroItem].self, from: data) {
            self.macros = decoded
        } else {
            self.macros = MacroItem.defaults
        }
    }
    
    func saveMacro(_ macro: MacroItem) {
        if let index = macros.firstIndex(where: { $0.id == macro.id }) {
            macros[index] = macro
        } else {
            macros.append(macro)
        }
        persistMacros()
    }
    
    func deleteMacro(at offsets: IndexSet) {
        macros.remove(atOffsets: offsets)
        persistMacros()
    }
    
    private func persistMacros() {
        if let encoded = try? JSONEncoder().encode(macros) {
            UserDefaults.standard.set(encoded, forKey: "macros_\(profile.id)")
        }
    }
    
    func runMacro(_ macro: MacroItem) {
        if macro.isAppleScript {
            runAppleScript(macro.command)
        } else {
            executeMacro(macro.command)
        }
    }
    
    func connect() {
        isConnecting = true
        Task {
            do {
                try await sshClient.connect(profile: profile)
                await MainActor.run { isConnecting = false }
                try await startShell()
            } catch {
                await MainActor.run {
                    isConnecting = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func startShell() async throws {
        try await sshClient.startShell { [weak self] bytes in
            DispatchQueue.main.async {
                self?.terminalDataHandler?(bytes)
            }
        }
        await MainActor.run { isShellReady = true }
    }

    func sendToShell(_ data: [UInt8]) {
        Task {
            try? await sshClient.writeToShell(data)
        }
    }

    func resizeShell(cols: Int, rows: Int) {
        Task {
            try? await sshClient.resizeShell(cols: cols, rows: rows)
        }
    }
    
    func executeMacro(_ command: String) {
        Task {
            do {
                let result = try await sshClient.executeCommand(command)
                await MainActor.run {
                    outputLog += "\n> \(command)\n\(result)"
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func runAppleScript(_ script: String) {
        Task {
            do {
                let bashCmd = ITermController.wrapForBashExecution(script)
                let result = try await sshClient.executeCommand(bashCmd)
                print("AppleScript Result: \(result)")
            } catch {
                print("AppleScript Error: \(error)")
                await MainActor.run {
                    errorMessage = "Script Failed: \(error.localizedDescription)"
                }
            }
        }
    }
}
