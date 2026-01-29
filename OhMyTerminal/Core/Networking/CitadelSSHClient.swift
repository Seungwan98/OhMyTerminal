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
    private var stdinWriter: TTYStdinWriter?
    private var shellTask: Task<Void, Error>?
    
    func connect(profile: ServerProfile) async throws {
        await MainActor.run {
            self.connectionStatus = "Connecting to \(profile.host)..."
        }
        
        do {
            // Citadel connection logic (0.12 API)
            let client = try await SSHClient.connect(
                host: profile.host,
                port: profile.port,
                authenticationMethod: .passwordBased(
                    username: profile.username,
                    password: profile.password ?? ""
                ),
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
        shellTask?.cancel()
        shellTask = nil
        stdinWriter = nil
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
        return String(buffer: output)
    }
    
    func startShell(onData: @escaping @Sendable ([UInt8]) -> Void) async throws {
        guard let client = client else {
            throw AppError.sshConnectionFailed("Not connected")
        }

        shellTask = Task {
            try await client.withPTY(
                .init(
                    wantReply: true,
                    term: "xterm-256color",
                    terminalCharacterWidth: 80,
                    terminalRowHeight: 24,
                    terminalPixelWidth: 0,
                    terminalPixelHeight: 0,
                    terminalModes: .init([:])
                )
            ) { [weak self] inbound, writer in
                self?.stdinWriter = writer

                for try await chunk in inbound {
                    switch chunk {
                    case .stdout(let buffer):
                        onData(Array(buffer.readableBytesView))
                    case .stderr(let buffer):
                        onData(Array(buffer.readableBytesView))
                    }
                }
            }
        }
    }

    func writeToShell(_ data: [UInt8]) async throws {
        guard let writer = stdinWriter else { return }
        var buffer = ByteBufferAllocator().buffer(capacity: data.count)
        buffer.writeBytes(data)
        try await writer.write(buffer)
    }

    func resizeShell(cols: Int, rows: Int) async throws {
        guard let writer = stdinWriter else { return }
        try await writer.changeSize(cols: cols, rows: rows, pixelWidth: 0, pixelHeight: 0)
    }
}

extension String {
    init(buffer: ByteBuffer) {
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
    func startShell(onData: @escaping @Sendable ([UInt8]) -> Void) async throws {}
    func writeToShell(_ data: [UInt8]) async throws {}
    func resizeShell(cols: Int, rows: Int) async throws {}
}
#endif
