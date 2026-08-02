import Foundation

enum CleanError: LocalizedError {
    case notInCatalog
    case pathNotAllowed(String)
    case nothingToClean

    var errorDescription: String? {
        switch self {
        case .notInCatalog:
            String(localized: "This item is not in the app's catalog, so it cannot be cleaned from the app.", comment: "Clean error: item not in catalog")
        case let .pathNotAllowed(path):
            String(localized: "Refusing to delete '\(path)': outside the allowed locations.", comment: "Clean error: path outside allowed locations")
        case .nothingToClean:
            String(localized: "The folder does not exist or is already empty.", comment: "Clean error: nothing to clean")
        }
    }
}

/// Result of a completed clean, used by the confirmation card.
struct CleanResult: Identifiable, Sendable {
    let id = UUID()
    let itemName: String
    let bytesFreed: Int64
    let finishedAt: Date
    /// Item size right before the clean ran.
    var sizeBefore: Int64 = 0
    /// Item size right after the clean ran (ideally 0).
    var sizeAfter: Int64 = 0
    /// Overall volume used space before the clean ran.
    var volumeUsedBefore: Int64 = 0
    /// Overall volume used space after the clean ran.
    var volumeUsedAfter: Int64 = 0
}

/// Performs deletions. Only accepts items from `StorageCatalog` and only
/// touches paths inside an explicit allowlist (`~/Library`, `~/.gradle`, `~/.android`).
enum CleanService {
    static func perform(_ item: StorageItem) async throws {
        guard StorageCatalog.contains(item.id) else { throw CleanError.notInCatalog }

        switch item.cleanStrategy {
        case .contentsOfDirectory:
            try await removeContents(of: item.expandedPath)
        case .removeDirectory:
            try await remove(path: item.expandedPath)
        case .simctlDeleteUnavailable:
            try await ShellCommandService.run(
                "/usr/bin/xcrun",
                arguments: ["simctl", "delete", "unavailable"]
            )
        case let .contentsMatchingPrefix(prefix):
            try await removeContents(of: item.expandedPath, namePrefix: prefix)
        }
    }

    // MARK: - File operations

    private static var allowedRoots: [String] {
        let home = NSHomeDirectory()
        return [
            home + "/Library/",
            home + "/.gradle/",
            home + "/.android/",
        ]
    }

    private static func validateAllowed(_ path: String) throws {
        let isAllowed = allowedRoots.contains { root in
            path.hasPrefix(root) && path.count > root.count
        }
        guard isAllowed else {
            throw CleanError.pathNotAllowed(path)
        }
    }

    private static func removeContents(of path: String, namePrefix: String? = nil) async throws {
        try validateAllowed(path)
        try await Task.detached(priority: .userInitiated) {
            let fileManager = FileManager.default
            guard fileManager.fileExists(atPath: path) else { throw CleanError.nothingToClean }
            let children = try fileManager.contentsOfDirectory(atPath: path)
            let targets: [String]
            if let namePrefix {
                targets = children.filter { $0.hasPrefix(namePrefix) }
            } else {
                targets = children
            }
            guard !targets.isEmpty else { throw CleanError.nothingToClean }
            for child in targets {
                let childPath = (path as NSString).appendingPathComponent(child)
                do {
                    try fileManager.removeItem(atPath: childPath)
                } catch CocoaError.fileNoSuchFile {
                    continue
                }
            }
        }.value
    }

    private static func remove(path: String) async throws {
        try validateAllowed(path)
        try await Task.detached(priority: .userInitiated) {
            let fileManager = FileManager.default
            guard fileManager.fileExists(atPath: path) else { throw CleanError.nothingToClean }
            try fileManager.removeItem(atPath: path)
        }.value
    }
}
