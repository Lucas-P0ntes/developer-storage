import Foundation

/// Capacity snapshot of the startup volume.
struct DiskVolumeInfo: Hashable, Sendable {
    let name: String
    let totalBytes: Int64
    let freeBytes: Int64

    var usedBytes: Int64 { max(0, totalBytes - freeBytes) }

    var usedFraction: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(usedBytes) / Double(totalBytes)
    }
}

/// Result of measuring one catalog folder on disk.
struct StorageMeasurement: Hashable, Sendable {
    var exists: Bool
    var sizeBytes: Int64?
    var lastModified: Date?

    static let notFound = StorageMeasurement(exists: false, sizeBytes: nil, lastModified: nil)
}

extension Int64 {
    /// "1.2 GB"-style file size string.
    var formattedBytes: String {
        ByteCountFormatter.string(fromByteCount: self, countStyle: .file)
    }
}
