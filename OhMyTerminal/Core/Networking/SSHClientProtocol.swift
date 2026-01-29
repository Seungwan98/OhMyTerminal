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
    
    /// Writes data to the interactive shell stream
    func writeToStream(_ data: String)
    
    /// Resizes the remote PTY window
    func resizeWindow(cols: Int, rows: Int)
}
