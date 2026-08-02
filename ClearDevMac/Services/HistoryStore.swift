import Foundation

/// Persists the list of completed cleans to disk so it survives relaunches.
enum HistoryStore {
    private static let maxEntries = 200
    private static let fileName = "history.json"

    static func load() -> [CleaningHistoryEntry] {
        guard let url = fileURL(), let data = try? Data(contentsOf: url) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([CleaningHistoryEntry].self, from: data)) ?? []
    }

    /// Appends one entry and trims the oldest ones beyond `maxEntries`.
    static func append(_ entry: CleaningHistoryEntry, to existing: [CleaningHistoryEntry]) -> [CleaningHistoryEntry] {
        var updated = existing
        updated.insert(entry, at: 0)
        if updated.count > maxEntries {
            updated.removeLast(updated.count - maxEntries)
        }
        save(updated)
        return updated
    }

    static func clear() {
        save([])
    }

    private static func save(_ entries: [CleaningHistoryEntry]) {
        guard let url = fileURL() else { return }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(entries) else { return }
        try? data.write(to: url, options: .atomic)
    }

    private static func fileURL() -> URL? {
        guard let directory = PersistenceLocation.appSupportDirectory() else { return nil }
        return directory.appendingPathComponent(fileName)
    }
}

/// Shared "Application Support/Developer Storage" folder used by the on-disk stores.
enum PersistenceLocation {
    static func appSupportDirectory() -> URL? {
        let fileManager = FileManager.default
        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let directory = base.appendingPathComponent("Developer Storage", isDirectory: true)
        if !fileManager.fileExists(atPath: directory.path) {
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }
}
