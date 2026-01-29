//
//  ServerProfile.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation

struct ServerProfile: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var host: String
    var port: Int = 22
    var username: String
    // In a real app, passwords should be stored in Keychain.
    // This is a simplified model for the prototype.
    var password: String? 
    var privateKeyPath: String?
    
    static let preview = ServerProfile(
        name: "Local Mac",
        host: "192.168.1.10",
        username: "user",
        password: "password"
    )
}
