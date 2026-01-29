//
//  AppError.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation

enum AppError: LocalizedError {
    case invalidURL
    case sshConnectionFailed(String)
    case authenticationFailed
    case commandFailed(String)
    case scriptExecutionFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The provided host or port is invalid."
        case .sshConnectionFailed(let reason):
            return "Failed to connect to SSH: \(reason)"
        case .authenticationFailed:
            return "Authentication failed. Please check your credentials."
        case .commandFailed(let reason):
            return "Command execution failed: \(reason)"
        case .scriptExecutionFailed:
            return "Failed to execute AppleScript on remote machine."
        }
    }
}
