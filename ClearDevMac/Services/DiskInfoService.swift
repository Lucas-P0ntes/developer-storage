import Foundation

enum DiskInfoService {
    /// Capacity information for the startup volume.
    static func currentVolume() -> DiskVolumeInfo? {
        let url = URL(fileURLWithPath: "/")
        let keys: Set<URLResourceKey> = [
            .volumeNameKey,
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey,
        ]
        guard let values = try? url.resourceValues(forKeys: keys),
              let total = values.volumeTotalCapacity
        else { return nil }

        return DiskVolumeInfo(
            name: values.volumeName ?? "Macintosh HD",
            totalBytes: Int64(total),
            freeBytes: values.volumeAvailableCapacityForImportantUsage ?? 0
        )
    }
}
