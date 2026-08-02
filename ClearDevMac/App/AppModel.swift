import Foundation
import Observation

enum SidebarSelection: Hashable {
    case dashboard
    case category(StorageCategory)
    case history
    case settings
}

enum SortOption: String, CaseIterable, Identifiable {
    case size = "Size"
    case name = "Name"
    case risk = "Risk"

    var id: String { rawValue }

    /// Localized text shown in the Sort By picker (`rawValue` stays fixed for identity).
    var displayName: String {
        switch self {
        case .size: String(localized: "Size", comment: "Sort option: by size")
        case .name: String(localized: "Name", comment: "Sort option: by name")
        case .risk: String(localized: "Risk", comment: "Sort option: by risk level")
        }
    }
}

@MainActor
@Observable
final class AppModel {
    // MARK: - Navigation & filters

    var sidebarSelection: SidebarSelection? = .dashboard {
        didSet {
            // Leaving a category (e.g. to Settings or History) should drop the
            // detail selection, so the inspector doesn't keep showing a stale item.
            guard case .category = sidebarSelection else {
                selectedItemID = nil
                return
            }
        }
    }
    var selectedItemID: StorageItem.ID?
    var searchText = ""
    var riskFilter: RiskLevel?
    var sortOption: SortOption = .size

    // MARK: - Command palette

    var isCommandPaletteVisible = false
    /// Set by the export toolbar menu or the command palette; consumed by a single
    /// `.fileExporter` at the root of the app so export works from any screen.
    var pendingExportFormat: ExportFormat?

    // MARK: - Scan state

    var volume: DiskVolumeInfo?
    var measurements: [StorageItem.ID: StorageMeasurement] = [:]
    var isScanning = false
    var scanCompleted = 0
    var scanTotal = 0
    /// Item IDs still being measured in the current scan.
    var pendingScanItemIDs: Set<StorageItem.ID> = []
    var lastScanDate: Date?
    var hasFullDiskAccess = true

    /// Human-readable progress, e.g. "3 of 6".
    var scanProgressLabel: String {
        String(localized: "\(scanCompleted) of \(max(scanTotal, 1))", comment: "Scan progress, e.g. 3 of 6")
    }

    var scanFraction: Double {
        guard scanTotal > 0 else { return 0 }
        return Double(scanCompleted) / Double(scanTotal)
    }

    /// Names of folders still being measured (for the status banner).
    var pendingScanItemNames: [String] {
        StorageCatalog.items
            .filter { pendingScanItemIDs.contains($0.id) }
            .map(\.name)
    }

    func isMeasuring(_ item: StorageItem) -> Bool {
        isScanning && pendingScanItemIDs.contains(item.id)
    }

    // MARK: - Clean state

    var itemPendingClean: StorageItem?
    var isCleaning = false
    var lastCleanResult: CleanResult?
    var cleanErrorMessage: String?

    // MARK: - History

    var historyEntries: [CleaningHistoryEntry] = []

    /// Newest-first, capped for compact dashboard previews.
    func recentHistory(limit: Int = 3) -> [CleaningHistoryEntry] {
        Array(historyEntries.prefix(limit))
    }

    func clearHistory() {
        historyEntries = []
        HistoryStore.clear()
    }

    // MARK: - Settings

    var readOnlyMode: Bool {
        didSet { UserDefaults.standard.set(readOnlyMode, forKey: Self.readOnlyKey) }
    }

    var showMenuBarExtra: Bool {
        didSet { UserDefaults.standard.set(showMenuBarExtra, forKey: Self.showMenuBarExtraKey) }
    }

    private static let readOnlyKey = "readOnlyMode"
    private static let showMenuBarExtraKey = "showMenuBarExtra"

    init() {
        readOnlyMode = UserDefaults.standard.bool(forKey: Self.readOnlyKey)
        showMenuBarExtra = UserDefaults.standard.object(forKey: Self.showMenuBarExtraKey) as? Bool ?? true
        historyEntries = HistoryStore.load()
    }

    // MARK: - Derived data

    var selectedItem: StorageItem? {
        StorageCatalog.item(id: selectedItemID)
    }

    func measurement(for item: StorageItem) -> StorageMeasurement? {
        measurements[item.id]
    }

    func sizeBytes(for item: StorageItem) -> Int64 {
        measurements[item.id]?.sizeBytes ?? 0
    }

    /// Sum of everything measured — all catalog items are safe/review.
    var recoverableBytes: Int64 {
        StorageCatalog.items.reduce(0) { $0 + sizeBytes(for: $1) }
    }

    var largestMeasuredBytes: Int64 {
        StorageCatalog.items.map { sizeBytes(for: $0) }.max() ?? 0
    }

    var topConsumers: [StorageItem] {
        StorageCatalog.items
            .filter { measurements[$0.id]?.exists == true }
            .sorted { sizeBytes(for: $0) > sizeBytes(for: $1) }
    }

    func items(in category: StorageCategory) -> [StorageItem] {
        var result = StorageCatalog.items(in: category)

        if let riskFilter {
            result = result.filter { $0.risk == riskFilter }
        }
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if !query.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(query)
                    || $0.path.localizedCaseInsensitiveContains(query)
                    || $0.ownerApp.localizedCaseInsensitiveContains(query)
            }
        }

        switch sortOption {
        case .size:
            result.sort { sizeBytes(for: $0) > sizeBytes(for: $1) }
        case .name:
            result.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .risk:
            result.sort { $0.risk.sortRank > $1.risk.sortRank }
        }
        return result
    }

    func categoryTotalBytes(_ category: StorageCategory) -> Int64 {
        StorageCatalog.items(in: category).reduce(0) { $0 + sizeBytes(for: $1) }
    }

    func select(_ item: StorageItem) {
        sidebarSelection = .category(item.category)
        selectedItemID = item.id
    }

    // MARK: - Scanning

    func scanAll() async {
        guard !isScanning else { return }
        isScanning = true
        scanTotal = StorageCatalog.items.count
        scanCompleted = 0
        pendingScanItemIDs = Set(StorageCatalog.items.map(\.id))

        volume = DiskInfoService.currentVolume()
        hasFullDiskAccess = PermissionService.hasFullDiskAccess()

        await withTaskGroup(of: (StorageItem.ID, StorageMeasurement).self) { group in
            for item in StorageCatalog.items {
                group.addTask {
                    let measurement = await DirectorySizeService.shared.measure(path: item.expandedPath)
                    return (item.id, measurement)
                }
            }
            for await (id, measurement) in group {
                measurements[id] = measurement
                pendingScanItemIDs.remove(id)
                scanCompleted += 1
            }
        }

        volume = DiskInfoService.currentVolume()
        lastScanDate = .now
        pendingScanItemIDs = []
        isScanning = false
    }

    func rescan(_ item: StorageItem) async {
        measurements[item.id] = await DirectorySizeService.shared.measure(path: item.expandedPath)
        volume = DiskInfoService.currentVolume()
    }

    func recheckPermissions() {
        hasFullDiskAccess = PermissionService.hasFullDiskAccess()
    }

    // MARK: - Cleaning

    func requestClean(_ item: StorageItem) {
        guard !readOnlyMode else { return }
        itemPendingClean = item
    }

    func confirmClean(_ item: StorageItem) async {
        itemPendingClean = nil
        guard !readOnlyMode, !isCleaning else { return }

        isCleaning = true
        let bytesBefore = sizeBytes(for: item)
        let volumeUsedBefore = volume?.usedBytes ?? 0
        do {
            try await CleanService.perform(item)
            await rescan(item)
            let bytesAfter = sizeBytes(for: item)
            let bytesFreed = max(0, bytesBefore - bytesAfter)
            lastCleanResult = CleanResult(
                itemName: item.name,
                bytesFreed: bytesFreed,
                finishedAt: .now,
                sizeBefore: bytesBefore,
                sizeAfter: bytesAfter,
                volumeUsedBefore: volumeUsedBefore,
                volumeUsedAfter: volume?.usedBytes ?? volumeUsedBefore
            )
            recordHistoryEntry(for: item, bytesFreed: bytesFreed)
        } catch {
            await rescan(item)
            cleanErrorMessage = error.localizedDescription
        }
        isCleaning = false
    }

    private func recordHistoryEntry(for item: StorageItem, bytesFreed: Int64) {
        guard bytesFreed > 0 else { return }
        let entry = CleaningHistoryEntry(
            itemID: item.id,
            itemName: item.name,
            categoryTitle: item.category.title,
            riskLabel: item.risk.label,
            symbolName: item.symbolName,
            bytesFreed: bytesFreed,
            cleanedAt: .now
        )
        historyEntries = HistoryStore.append(entry, to: historyEntries)
    }
}
