# Agentic Coding Instructions for OhMyTerminal

This document serves as the primary source of truth for AI agents (and human developers) working on the OhMyTerminal repository. Adherence to these guidelines is mandatory to ensure consistency, maintainability, and code quality.

## 1. Environment & Build

### 1.1 Project Structure
- **Language:** Swift 5+
- **Framework:** SwiftUI
- **Project File:** `OhMyTerminal.xcodeproj`
- **Main Scheme:** `OhMyTerminal`

### 1.2 Build Commands
To build the project via command line:
```bash
# Build for the default destination (usually the local Mac)
xcodebuild -scheme OhMyTerminal build

# Build for a specific destination (e.g., generic macOS)
xcodebuild -scheme OhMyTerminal -destination 'platform=macOS' build
```

### 1.3 Testing
*Note: Currently, no separate test target appears to be configured. When adding tests:*
- **Command:** `xcodebuild test -scheme OhMyTerminal -destination 'platform=macOS'`
- **Single Test:** To run a specific test case (once implemented):
  ```bash
  xcodebuild test -scheme OhMyTerminal -destination 'platform=macOS' -only-testing:TestTarget/TestClass/testMethod
  ```

### 1.4 Linting
- Follow standard Swift API Design Guidelines.
- If `SwiftLint` is added in the future, run it via `swiftlint` in the root directory.

---

## 2. Code Style & Conventions

### 2.1 Formatting
- **Indentation:** Use **4 spaces**. Do not use tabs.
- **Line Width:** Aim for 120 characters maximum, though readability takes precedence.
- **Braces:** Open braces on the same line.
  ```swift
  // Correct
  if condition {
      // ...
  }

  // Incorrect
  if condition
  {
      // ...
  }
  ```
- **Vertical Whitespace:**
  - Leave one empty line between functions/methods.
  - Leave one empty line after imports.
  - Leave one empty line before the end of the file.

### 2.2 Naming Conventions
- **Types (Classes, Structs, Enums, Protocols):** PascalCase (e.g., `ContentView`, `OhMyTerminalApp`).
- **Variables & Functions:** camelCase (e.g., `body`, `fetchData`).
- **Constants:** camelCase (e.g., `maxRetries`).
- **Enums Cases:** camelCase (e.g., `.success`, `.networkError`).
- **Acronyms:** Treat as words (e.g., `HttpServer` not `HTTPServer`, `urlSession` not `URLSession`).

### 2.3 Swift Language Features
- **Type Inference:** Rely on type inference where possible.
  ```swift
  let message = "Hello" // Preferred
  let message: String = "Hello" // Avoid unless ambiguous
  ```
- **Self:** Avoid using `self.` unless required (e.g., in closures or to disambiguate properties).
- **Optionals:**
  - Use `if let` or `guard let` for unwrapping.
  - Avoid forced unwrapping (`!`) unless the app cannot function without the value (and crashing is preferable to an invalid state).
  - Use `??` for default values.
- **Closures:**
  - Use trailing closure syntax for the last argument.
  - Use shorthand arguments (`$0`) only for very short, one-line closures.
  ```swift
  // Preferred
  items.map { $0.title }

  // Avoid for complex logic
  items.map { item in
      let formatted = format(item.title)
      return formatted
  }
  ```

### 2.4 SwiftUI Specifics
- **View Composition:** Break large views into smaller, reusable components (`struct SubView: View`).
- **State Management:**
  - Use `@State` for local view state.
  - Use `@Binding` for passing write access to parents.
  - Use `@ObservedObject` or `@StateObject` for external data models.
- **Previews:** Use the `#Preview` macro (Swift 5.9+).
  ```swift
  #Preview {
      ContentView()
  }
  ```

### 2.5 Error Handling
- Use Swift's `Error` protocol and `throw`.
- Handle errors with `do-catch` blocks.
- For UI error presentation, standard practice is to use an alert or a toast bound to an error state.

### 2.6 Imports
- Import only what is necessary.
- Group system framework imports (e.g., `import SwiftUI`) first, followed by third-party libraries, then internal modules (if any).
- Sort imports alphabetically within groups.

---

## 3. Documentation

- **Public API:** Document public methods and properties using standard Swift Markdown comments (`///`).
- **Complexity:** Add comments for non-obvious logic, explaining *why* a specific approach was taken.
- **Headers:** Maintain the existing file header format:
  ```swift
  //
  //  FileName.swift
  //  OhMyTerminal
  //
  //  Created by [Name] on [Date].
  //
  ```

## 4. Source Control
- **Commits:** Write clear, concise commit messages. Start with a verb (e.g., "Add feature", "Fix bug").
- **Git Ignore:** Ensure `.DS_Store` and `xcuserdata` are ignored.

## 5. Agent Workflow
1. **Analyze:** Always read the relevant files first to understand the context.
2. **Verify:** Before editing, verify standard patterns in existing files (`ContentView.swift` is a good reference).
3. **Implement:** Write code adhering to the style above.
4. **Test:** Since automated tests are currently minimal, verify logic via careful review and compilation.

---

## 6. Project Specification: Remote-iTerm-Controller

### 6.1 Overview
The goal is to build an iOS app that connects to a remote Mac via SSH to control iTerm2 and view the Mac's screen.
- **Primary Users:** Developers running commands on their Mac from an iPhone.
- **Core Features:** SSH Tunneling, iTerm2 AppleScript Control, Screen Viewing (VNC/Stream), Macro Buttons.

### 6.2 Architecture
The app follows a Clean Architecture pattern, separating networking, logic, and UI.

```mermaid
graph TD
    subgraph iOS_Client [iOS Client]
        UI[SwiftUI Layer]
        VM[ViewModel Layer]
        SSH[SSH Service]
        VNC[VNC Service]
        Macro[Macro Manager]
    end
    
    subgraph Transport
        SecureChannel[SSH Tunnel (Port 22)]
        VNCChannel[VNC/RFB (Port 5900)]
    end
    
    subgraph Mac_Target [Remote Mac]
        SSHD[sshd]
        iTerm[iTerm2]
        ScreenShare[Screen Sharing]
    end

    UI --> VM
    VM --> SSH & VNC & Macro
    SSH --> SecureChannel --> SSHD
    SSHD --> iTerm
    VNC --> VNCChannel --> ScreenShare
```

### 6.3 Folder Structure
Adhere to this structure for new files:
```text
OhMyTerminal/
├── App/                # App Entry & DI Container
├── Core/               # Low-level Logic
│   ├── Networking/     # SSH (SwiftTerm/NMSSH) & VNC
│   ├── Models/         # Data Models (Credentials, Command)
│   └── Error/          # AppError definitions
├── Features/           # UI Features
│   ├── Dashboard/      # Connection Hub
│   └── RemoteControl/  # Terminal, Macros, Screen View
├── Resources/          # Assets & Scripts
└── Utils/              # Extensions & Constants
```

### 6.4 Tech Stack Recommendations
- **SSH/Terminal:** SwiftTerm (Emulator), NMSSH or Libssh2 (Connection)
- **Screen Sharing:** VNC (RFB) Protocol or Snapshot polling via SSH
- **UI:** SwiftUI
- **Security:** KeychainAccess for credentials

---
*End of Rules*
