import Foundation

/// Measures folder sizes off the main thread, serialized through an actor.
actor DirectorySizeService {
    static let shared = DirectorySizeService()

    /// Walks the folder and sums allocated file sizes.
    /// Returns `.notFound` when the path does not exist on this Mac.
    func measure(path: String) -> StorageMeasurement {
        let fileManager = FileManager.default
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: path, isDirectory: &isDirectory) else {
            return .notFound
        }

        let url = URL(fileURLWithPath: path)
        let keys: Set<URLResourceKey> = [
            .isRegularFileKey,
            .totalFileAllocatedSizeKey,
            .fileAllocatedSizeKey,
        ]

        var totalBytes: Int64 = 0
        if isDirectory.boolValue {
            let enumerator = fileManager.enumerator(
                at: url,
                includingPropertiesForKeys: Array(keys),
                options: [],
                errorHandler: { _, _ in true }
            )
            while let entry = enumerator?.nextObject() as? URL {
                guard let values = try? entry.resourceValues(forKeys: keys),
                      values.isRegularFile == true
                else { continue }
                totalBytes += Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
            }
        } else if let values = try? url.resourceValues(forKeys: keys) {
            totalBytes = Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
        }

        let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?
            .contentModificationDate

        return StorageMeasurement(exists: true, sizeBytes: totalBytes, lastModified: modified)
    }
}
