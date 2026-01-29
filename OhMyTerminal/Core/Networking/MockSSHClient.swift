//
//  MockSSHClient.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation
import Combine

class MockSSHClient: SSHClientProtocol {
    @Published var isConnected: Bool = false
    @Published var connectionStatus: String = "Disconnected"
    
    func connect(profile: ServerProfile) async throws {
        DispatchQueue.main.async { self.connectionStatus = "Connecting..." }
        try await Task.sleep(nanoseconds: 1_000_000_000) // Simulate delay
        DispatchQueue.main.async {
            self.isConnected = true
            self.connectionStatus = "Connected to Mock Server"
        }
    }
    
    func disconnect() {
        self.isConnected = false
        self.connectionStatus = "Disconnected"
    }
    
    func executeCommand(_ command: String) async throws -> String {
        try await Task.sleep(nanoseconds: 500_000_000)
        return "Mock Output for command: \(command)\n"
    }
    
    func startShell(onData: @escaping @Sendable ([UInt8]) -> Void) async throws {
        let welcome = Array("Mock Shell Ready\r\n$ ".utf8)
        onData(welcome)
    }

    func writeToShell(_ data: [UInt8]) async throws {
        print("Mock Write: \(String(bytes: data, encoding: .utf8) ?? "")")
    }

    func resizeShell(cols: Int, rows: Int) async throws {
        print("Mock Resize: \(cols)x\(rows)")
    }
}
