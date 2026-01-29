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
    
    func writeToStream(_ data: String) {
        print("Mock Write: \(data)")
    }
    
    func resizeWindow(cols: Int, rows: Int) {
        print("Mock Resize: \(cols)x\(rows)")
    }
}
