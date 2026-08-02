import AppKit
import Foundation

/// Opens Terminal.app and runs a catalog command there, so the user can watch
/// the output. Requires the Automation (Apple Events) permission.
enum TerminalService {
    @MainActor
    static func run(command: String) {
        let escaped = command
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let source = """
        tell application "Terminal"
            activate
            do script "\(escaped)"
        end tell
        """
        var errorInfo: NSDictionary?
        NSAppleScript(source: source)?.executeAndReturnError(&errorInfo)
        if let errorInfo {
            NSLog("TerminalService: failed to run command in Terminal: %@", errorInfo)
        }
    }
}
