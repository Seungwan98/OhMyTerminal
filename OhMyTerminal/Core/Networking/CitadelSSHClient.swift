//
//  CitadelSSHClient.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation
import Combine
#if canImport(Citadel)
import Citadel
import NIO

class CitadelSSHClient: SSHClientProtocol {
    @Published var isConnected: Bool = false
    @Published var connectionStatus: String = "Disconnected"
    
    private var client: SSHClient?
    private var shellChannel: Channel?
    
    // For keeping the connection alive or handling async tasks
    private var task: Task<Void, Never>?
    
    func connect(profile: ServerProfile) async throws {
        await MainActor.run {
            self.connectionStatus = "Connecting to \(profile.host)..."
        }
        
        do {
            // Citadel connection logic
            let client = try await SSHClient.connect(
                host: profile.host,
                port: profile.port,
                authenticationMethod: .password(profile.password ?? ""),
                hostKeyValidator: .acceptAnything(), // Note: In prod, validate host keys!
                reconnect: .never
            )
            
            self.client = client
            
            await MainActor.run {
                self.isConnected = true
                self.connectionStatus = "Connected"
            }
            
            print("SSH Connected successfully")
            
        } catch {
            await MainActor.run {
                self.connectionStatus = "Failed: \(error.localizedDescription)"
                self.isConnected = false
            }
            throw AppError.sshConnectionFailed(error.localizedDescription)
        }
    }
    
    func disconnect() {
        Task {
            try? await client?.close()
            self.client = nil
            await MainActor.run {
                self.isConnected = false
                self.connectionStatus = "Disconnected"
            }
        }
    }
    
    func executeCommand(_ command: String) async throws -> String {
        guard let client = client else {
            throw AppError.sshConnectionFailed("Not connected")
        }
        
        let output = try await client.executeCommand(command)
        
        // Citadel returns output as ByteBuffer or Data, we convert to String
        // Merging stdout and stderr for simplicity
        var result = ""
        if let stdout = String(buffer: output.stdout) {
            result += stdout
        }
        if let stderr = String(buffer: output.stderr), !stderr.isEmpty {
            result += "\n[Error]\n\(stderr)"
        }
        return result
    }
    
    // Interactive shell stream (for Terminal View)
    // This is more complex in Citadel, simplified here for 'execute' focus
    func writeToStream(_ data: String) {
        // Implementation for interactive PTY would go here
        // Requires opening a .shell() channel and writing to its stdin
    }
    
    func resizeWindow(cols: Int, rows: Int) {
        // Send window change request
    }
}

extension String {
    init?(buffer: ByteBuffer) {
        self = buffer.getString(at: 0, length: buffer.readableBytes) ?? ""
    }
}

#else
// Fallback if Citadel is not added yet
class CitadelSSHClient: SSHClientProtocol {
    var isConnected: Bool = false
    var connectionStatus: String = "Library Missing"
    func connect(profile: ServerProfile) async throws { throw AppError.sshConnectionFailed("Citadel package missing") }
    func disconnect() {}
    func executeCommand(_ command: String) async throws -> String { return "" }
    func writeToStream(_ data: String) {}
    func resizeWindow(cols: Int, rows: Int) {}
}
#endif
