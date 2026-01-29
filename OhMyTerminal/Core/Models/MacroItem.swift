//
//  MacroItem.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation

struct MacroItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var command: String
    var iconName: String
    var isAppleScript: Bool = false
    
    static let defaults: [MacroItem] = [
        MacroItem(title: "New Tab", command: ITermController.createNewTabScript(), iconName: "plus.square", isAppleScript: true),
        MacroItem(title: "Git Pull", command: "git pull", iconName: "arrow.down.circle", isAppleScript: false),
        MacroItem(title: "Top", command: "top", iconName: "chart.bar", isAppleScript: false),
        MacroItem(title: "Clear", command: "clear", iconName: "xmark.circle", isAppleScript: false)
    ]
}
