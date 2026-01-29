//
//  ITermController.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation

/// Service responsible for constructing and parsing iTerm2 AppleScripts
struct ITermController {
    
    static func createNewTabScript(command: String? = nil) -> String {
        var script = """
        tell application "iTerm2"
            set newWindow to (create window with default profile)
        """
        
        if let cmd = command {
            script += """
            
            tell current session of newWindow
                write text "\(cmd)"
            end tell
            """
        }
        
        script += """
        
        end tell
        """
        return script
    }
    
    static func sendCommandToCurrentSessionScript(command: String) -> String {
        return """
        tell application "iTerm2"
            if (count of windows) > 0 then
                tell current session of current window
                    write text "\(command)"
                end tell
            end if
        end tell
        """
    }
    
    /// Wraps AppleScript in a bash command for remote execution
    static func wrapForBashExecution(_ script: String) -> String {
        let escaped = script.replacingOccurrences(of: "\"", with: "\\\"")
        return "osascript -e \"\(escaped)\""
    }
}
