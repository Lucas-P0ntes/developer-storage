import AppKit
import Foundation

enum PermissionService {
    /// Heuristic Full Disk Access check: tries to list TCC-protected folders.
    /// If none of the probe folders exist, assumes access is fine.
    static func hasFullDiskAccess() -> Bool {
        let home = NSHomeDirectory()
        let probes = [
            home + "/Library/Safari",
            home + "/Library/Mail",
            home + "/Library/Messages",
        ]
        let fileManager = FileManager.default
        var probedAny = false
        for probe in probes where fileManager.fileExists(atPath: probe) {
            probedAny = true
            if (try? fileManager.contentsOfDirectory(atPath: probe)) != nil {
                return true
            }
        }
        return !probedAny
    }

    static func openFullDiskAccessSettings() {
        let link = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        guard let url = URL(string: link) else { return }
        NSWorkspace.shared.open(url)
    }
}
