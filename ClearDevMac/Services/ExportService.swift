import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// One row of the exported report — a single catalog item with its latest measurement.
nonisolated struct ExportItemRow: Codable, Sendable {
    let name: String
    let path: String
    let category: String
    let risk: String
    let ownerApp: String
    let sizeBytes: Int64
    let lastModified: Date?
}

/// Full snapshot of disk usage and catalog measurements, ready to export.
nonisolated struct ExportReport: Codable, Sendable {
    let generatedAt: Date
    let volumeName: String?
    let totalBytes: Int64
    let usedBytes: Int64
    let freeBytes: Int64
    let recoverableBytes: Int64
    let items: [ExportItemRow]
}

enum ExportFormat: String, Identifiable {
    case json
    case csv

    var id: String { rawValue }

    var contentType: UTType {
        switch self {
        case .json: .json
        case .csv: .commaSeparatedText
        }
    }

    var fileExtension: String {
        switch self {
        case .json: "json"
        case .csv: "csv"
        }
    }
}

/// Builds a point-in-time report of disk usage and known folders for export.
enum ExportService {
    @MainActor
    static func buildReport(from model: AppModel) -> ExportReport {
        let items = StorageCatalog.items.map { item in
            ExportItemRow(
                name: item.name,
                path: item.path,
                category: item.category.title,
                risk: item.risk.label,
                ownerApp: item.ownerApp,
                sizeBytes: model.sizeBytes(for: item),
                lastModified: model.measurement(for: item)?.lastModified
            )
        }
        return ExportReport(
            generatedAt: .now,
            volumeName: model.volume?.name,
            totalBytes: model.volume?.totalBytes ?? 0,
            usedBytes: model.volume?.usedBytes ?? 0,
            freeBytes: model.volume?.freeBytes ?? 0,
            recoverableBytes: model.recoverableBytes,
            items: items
        )
    }

    nonisolated static func json(from report: ExportReport) -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? encoder.encode(report)) ?? Data()
    }

    nonisolated static func csv(from report: ExportReport) -> Data {
        var lines = ["Name,Path,Category,Risk,Owner App,Size (bytes),Last Modified"]
        let dateFormatter = ISO8601DateFormatter()
        for row in report.items {
            let modified = row.lastModified.map(dateFormatter.string(from:)) ?? ""
            let fields = [
                row.name,
                row.path,
                row.category,
                row.risk,
                row.ownerApp,
                String(row.sizeBytes),
                modified,
            ]
            lines.append(fields.map(csvEscape).joined(separator: ","))
        }
        let csvString = lines.joined(separator: "\n")
        return Data(csvString.utf8)
    }

    nonisolated private static func csvEscape(_ field: String) -> String {
        guard field.contains(",") || field.contains("\"") || field.contains("\n") else { return field }
        return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
    }
}

/// Wraps exported report data for SwiftUI's `.fileExporter`.
struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json, .commaSeparatedText] }

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
