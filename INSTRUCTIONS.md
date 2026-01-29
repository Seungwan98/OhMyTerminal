# OhMyTerminal Implementation Instructions

I have generated the complete source code for the **Remote-iTerm-Controller** app. However, because this is an Xcode project, you must manually add the files to the project and install dependencies.

## 1. Add Files to Xcode
The file structure has been created on your disk. You need to import these folders into the Xcode project.

1.  Open `OhMyTerminal.xcodeproj`.
2.  **Delete** the existing `ContentView.swift` (reference only, I already deleted the file from disk).
3.  Right-click on the `OhMyTerminal` folder in the Project Navigator (left sidebar).
4.  Select **"Add Files to 'OhMyTerminal'..."**.
5.  Select the following folders from the file picker:
    *   `App`
    *   `Core`
    *   `Features`
    *   `Utils`
6.  **Important:** Ensure "Create groups" is selected and "Add to targets" checks `OhMyTerminal`.

## 2. Add Dependencies (SPM)
This project requires **SwiftTerm** for the terminal emulator.

1.  In Xcode, go to **File > Add Package Dependencies...**
2.  Enter the URL: `https://github.com/migueldeicaza/SwiftTerm`
3.  Click **Add Package**.

*(Optional)* If you want real SSH support immediately (instead of the Mock), add:
*   `https://github.com/kishikawakatsumi/KeychainAccess` (for saving passwords)
*   `https://github.com/citadel-ssh/Citadel` (Pure Swift SSH)

## 3. Build & Run
1.  Select the `OhMyTerminal` scheme.
2.  Press **Cmd+R** to run.
3.  The app will launch with a Dashboard.
4.  Tap the "+" or select the "Local Mac" preview.
5.  It will connect using the **Mock SSH Client** (Simulated connection).

## 4. Switching to Real SSH
To enable real SSH:
1.  Open `RemoteSessionView.swift` and `RemoteSessionViewModel.swift`.
2.  Replace `MockSSHClient` with a real implementation using Citadel or NMSSH.
3.  Uncomment the `#if canImport(SwiftTerm)` blocks in `TerminalView.swift` once the package is installed.

## Generated Architecture
*   **App:** Entry point (`OhMyTerminalApp.swift`).
*   **Core:**
    *   `Models`: `ServerProfile`
    *   `Networking`: `SSHClientProtocol`, `ITermController`
*   **Features:**
    *   `Dashboard`: Manage servers.
    *   `RemoteControl`: Terminal & Macros.
