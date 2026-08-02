import SwiftUI

struct DashboardView: View {
    @Environment(AppModel.self) private var model

    private let columns = [GridItem(.adaptive(minimum: 250), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if model.isScanning {
                    ScanStatusBanner()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                if !model.hasFullDiskAccess {
                    PermissionGateView()
                }

                StorageOverviewCard()

                RecentCleaningsCard()

                RiskLegend()

                HStack {
                    Text("Top Consumers")
                        .font(.title3.weight(.semibold))
                    if model.isScanning {
                        Text("Updating…")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tint)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.tint.opacity(0.12), in: Capsule())
                    }
                }

                if model.isScanning && model.topConsumers.isEmpty {
                    scanningPlaceholder
                } else if model.topConsumers.isEmpty && !model.isScanning {
                    ContentUnavailableView(
                        "Nothing Measured Yet",
                        systemImage: "magnifyingglass",
                        description: Text("None of the known developer folders were found on this Mac.")
                    )
                    .frame(maxWidth: .infinity)
                } else {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(model.isScanning ? StorageCatalog.items : model.topConsumers) { item in
                            ConsumerCard(item: item)
                        }
                    }
                }
            }
            .padding(16)
            .animation(.smooth(duration: 0.3), value: model.isScanning)
        }
        .navigationTitle("Storage")
        .toolbar {
            ToolbarItem {
                if model.isScanning {
                    HStack(spacing: 6) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Scanning \(model.scanProgressLabel)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText())
                    }
                    .help("Measuring folder sizes")
                }
            }
            ToolbarItem {
                Menu {
                    Button {
                        model.pendingExportFormat = .json
                    } label: {
                        Text("Export as JSON…")
                    }
                    Button {
                        model.pendingExportFormat = .csv
                    } label: {
                        Text("Export as CSV…")
                    }
                } label: {
                    Label("Export Report", systemImage: "square.and.arrow.up")
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .help("Export a snapshot of disk usage and known folders")
            }
            ToolbarItem {
                Button {
                    Task { await model.scanAll() }
                } label: {
                    Label("Scan Again", systemImage: "arrow.clockwise")
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(model.isScanning)
                .help("Measure all known folders again")
            }
        }
    }

    private var scanningPlaceholder: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Measuring folders…")
                .font(.callout.weight(.medium))
            Text("\(model.scanProgressLabel) complete")
                .font(.caption)
                .foregroundStyle(.secondary)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .accessibilityElement(children: .combine)
    }
}

/// Compact card used in the Top Consumers grid.
private struct ConsumerCard: View {
    @Environment(AppModel.self) private var model
    let item: StorageItem

    var body: some View {
        Button {
            model.select(item)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: item.symbolName)
                        .font(.title3)
                        .foregroundStyle(.tint)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                    Text(item.name)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    RiskBadge(risk: item.risk, compact: true)
                }

                Text(sizeLabel)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(model.isMeasuring(item) ? .secondary : .primary)
                    .contentTransition(.numericText())

                if model.isMeasuring(item) {
                    ProgressView()
                        .controlSize(.small)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    SizeBar(fraction: fraction, tint: item.risk.color)
                }

                Text(model.isMeasuring(item) ? String(localized: "Measuring…", comment: "Placeholder while a folder size is being measured") : item.ownerApp)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(.separator, lineWidth: 0.5)
            )
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .opacity(model.isMeasuring(item) ? 0.75 : 1)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Shows details and cleaning options")
    }

    private var sizeLabel: String {
        if model.isMeasuring(item) { return String(localized: "…", comment: "Short placeholder while a value is being measured") }
        if model.measurement(for: item)?.exists == false { return String(localized: "0 bytes", comment: "Size shown when a folder does not exist") }
        return model.sizeBytes(for: item).formattedBytes
    }

    private var accessibilityLabel: String {
        if model.isMeasuring(item) {
            return String(localized: "\(item.name), measuring size", comment: "Accessibility label while a consumer card is being measured")
        }
        return String(localized: "\(item.name), \(model.sizeBytes(for: item).formattedBytes), risk \(item.risk.label)", comment: "Accessibility label with item name, size and risk")
    }

    private var fraction: Double {
        let largest = model.largestMeasuredBytes
        guard largest > 0 else { return 0 }
        return Double(model.sizeBytes(for: item)) / Double(largest)
    }
}
