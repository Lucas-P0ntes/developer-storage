import SwiftUI

/// A single row representing one completed clean, shared by the dashboard preview and the full history list.
struct HistoryRow: View {
    let entry: CleaningHistoryEntry

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.symbolName)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.itemName)
                    .font(.callout.weight(.medium))
                Text(entry.categoryTitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(String(localized: "\(entry.bytesFreed.formattedBytes) freed", comment: "History row: amount of space freed by a clean"))
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.green)
                Text(entry.cleanedAt, format: .relative(presentation: .named))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            String(
                localized: "\(entry.itemName), \(entry.bytesFreed.formattedBytes) freed, \(entry.cleanedAt.formatted(.relative(presentation: .named)))",
                comment: "Accessibility label for a history row"
            )
        )
    }
}
