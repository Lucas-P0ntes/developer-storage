import Foundation

/// A terminal command with a human-readable label, shown in the detail view.
struct LabeledCommand: Identifiable, Hashable, Sendable {
    let label: String
    let command: String

    var id: String { command }
}

/// How the in-app Clean action removes data for an item.
enum CleanStrategy: Hashable, Sendable {
    /// Delete everything inside the folder, keeping the folder itself (`path/*`).
    case contentsOfDirectory
    /// Delete the folder itself; the system recreates it on demand.
    case removeDirectory
    /// Run `xcrun simctl delete unavailable` instead of touching the file system directly.
    case simctlDeleteUnavailable
    /// Delete only immediate children whose names start with the given prefix (e.g. `AndroidStudio` under `~/Library/Caches/Google`).
    case contentsMatchingPrefix(String)
}

/// A known macOS folder the app understands, measures and can clean.
struct StorageItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let symbolName: String
    /// Tilde-style path, e.g. `~/Library/Developer/Xcode/DerivedData`.
    let path: String
    let ownerApp: String
    let category: StorageCategory
    let risk: RiskLevel
    let summary: String
    let createdBy: String
    let whenUsed: String
    let whenSafeToDelete: String
    let whenNotToDelete: String
    let recreationBehavior: String
    let devImpact: String
    let recreationEstimate: String
    let sizeCommand: String
    let cleanCommand: String
    let cleanStrategy: CleanStrategy
    var extraCommands: [LabeledCommand] = []
    var learnMoreURL: URL? = nil

    var expandedPath: String {
        (path as NSString).expandingTildeInPath
    }
}
