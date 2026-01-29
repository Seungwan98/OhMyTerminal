//
//  SSHClientProtocol.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation
import Combine

protocol SSHClientProtocol: ObservableObject {
    var isConnected: Bool { get }
    var connectionStatus: String { get }

    func connect(profile: ServerProfile) async throws
    func disconnect()

    /// Executes a command and returns the output string (non-interactive)
    func executeCommand(_ command: String) async throws -> String

    /// Opens an interactive shell session. Calls onData with received bytes.
    func startShell(onData: @escaping @Sendable ([UInt8]) -> Void) async throws

    /// Writes raw bytes to the interactive shell stream
    func writeToShell(_ data: [UInt8]) async throws

    /// Resizes the remote PTY window
    func resizeShell(cols: Int, rows: Int) async throws
}
