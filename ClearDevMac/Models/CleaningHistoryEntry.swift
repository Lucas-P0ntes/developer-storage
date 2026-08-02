import Foundation

/// A record of a single completed clean, persisted to disk so it survives relaunches.
struct CleaningHistoryEntry: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let itemID: String
    let itemName: String
    let categoryTitle: String
    let riskLabel: String
    let symbolName: String
    let bytesFreed: Int64
    let cleanedAt: Date

    init(
        id: UUID = UUID(),
        itemID: String,
        itemName: String,
        categoryTitle: String,
        riskLabel: String,
        symbolName: String,
        bytesFreed: Int64,
        cleanedAt: Date
    ) {
        self.id = id
        self.itemID = itemID
        self.itemName = itemName
        self.categoryTitle = categoryTitle
        self.riskLabel = riskLabel
        self.symbolName = symbolName
        self.bytesFreed = bytesFreed
        self.cleanedAt = cleanedAt
    }
}
