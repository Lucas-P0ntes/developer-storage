import SwiftUI

struct StorageItemRow: View {
    @Environment(AppModel.self) private var model
    let item: StorageItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.symbolName)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 34, height: 34)
                .background(.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(item.name)
                        .font(.headline)
                    RiskBadge(risk: item.risk, compact: true)
                    if model.isMeasuring(item) {
                        Text("Measuring")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.tint)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.tint.opacity(0.12), in: Capsule())
                    } else if measurement?.exists == false {
                        Text("Not found")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.quaternary, in: Capsule())
                    }
                }
                Text(item.path)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                if model.isMeasuring(item) {
                    HStack(spacing: 6) {
                        ProgressView()
                            .controlSize(.mini)
                        Text("Measuring…")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text(sizeText)
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .contentTransition(.numericText())
                    SizeBar(fraction: fraction, tint: item.risk.color)
                        .frame(width: 88)
                    if let modified = measurement?.lastModified {
                        Text(modified, format: .relative(presentation: .named))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .padding(.vertical, 5)
        .opacity(model.isMeasuring(item) ? 0.8 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .contextMenu {
            Button {
                model.requestClean(item)
            } label: {
                Label(cleanButtonTitle, systemImage: "trash")
            }
            .disabled(model.readOnlyMode || exists == false || model.isCleaning || model.isMeasuring(item))

            Divider()

            Button {
                FinderService.reveal(path: item.expandedPath)
            } label: {
                Label("Open in Finder", systemImage: "folder")
            }
            .disabled(exists == false)

            Button {
                ClipboardService.copy(item.expandedPath)
            } label: {
                Label("Copy path", systemImage: "document.on.document")
            }

            Button {
                ClipboardService.copy(item.cleanCommand)
            } label: {
                Label("Copy Command", systemImage: "terminal")
            }
        }
    }

    private var measurement: StorageMeasurement? {
        model.measurement(for: item)
    }

    private var exists: Bool {
        measurement?.exists ?? true
    }

    private var cleanButtonTitle: String {
        item.cleanStrategy == .simctlDeleteUnavailable
            ? String(localized: "Clean Unavailable", comment: "Clean button title for the simctl-delete-unavailable strategy")
            : String(localized: "Clean", comment: "Clean button title")
    }

    private var sizeText: String {
        guard let measurement else { return String(localized: "—", comment: "Placeholder for a value that is not available") }
        guard measurement.exists else { return String(localized: "0 bytes", comment: "Size shown when a folder does not exist") }
        return (measurement.sizeBytes ?? 0).formattedBytes
    }

    private var accessibilityLabel: String {
        if model.isMeasuring(item) {
            return String(localized: "\(item.name), measuring size", comment: "Accessibility label while a row is being measured")
        }
        return String(localized: "\(item.name), \(sizeText)", comment: "Accessibility label with item name and size")
    }

    private var fraction: Double {
        let largest = model.largestMeasuredBytes
        guard largest > 0 else { return 0 }
        return Double(model.sizeBytes(for: item)) / Double(largest)
    }
}
