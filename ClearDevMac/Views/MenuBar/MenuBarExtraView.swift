import AppKit
import SwiftUI

/// Compact panel shown from the menu bar: a glance at recoverable space and one-tap cleaning
/// for the safest, fully-documented folders.
struct MenuBarExtraView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow

    private var safeItems: [StorageItem] {
        Array(
            StorageCatalog.items
                .filter { $0.risk == .safe && model.sizeBytes(for: $0) > 0 }
                .sorted { model.sizeBytes(for: $0) > model.sizeBytes(for: $1) }
                .prefix(4)
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            Divider()

            if safeItems.isEmpty {
                Text("No safe-to-clean folders found yet.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(safeItems) { item in
                        MenuBarItemRow(item: item)
                    }
                }
            }

            if model.readOnlyMode {
                Label("Read-only mode is on — open the app to clean", systemImage: "lock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack {
                Button {
                    Task { await model.scanAll() }
                } label: {
                    Label("Scan Now", systemImage: "arrow.clockwise")
                }
                .disabled(model.isScanning)

                Spacer()

                Button("Open Developer Storage") {
                    openWindow(id: "main")
                    NSApp.activate(ignoringOtherApps: true)
                }
            }
            .buttonStyle(.borderless)
            .font(.callout)
        }
        .padding(16)
        .frame(width: 300)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "internaldrive.fill")
                .font(.title2)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Developer Storage")
                    .font(.headline)
                Text(recoverableSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
            Spacer()
            if model.isScanning {
                ProgressView()
                    .controlSize(.small)
            }
        }
    }

    private var recoverableSummary: String {
        String(localized: "\(model.recoverableBytes.formattedBytes) recoverable", comment: "Menu bar panel: total recoverable space")
    }
}

private struct MenuBarItemRow: View {
    @Environment(AppModel.self) private var model
    let item: StorageItem

    var body: some View {
        HStack {
            Image(systemName: item.symbolName)
                .foregroundStyle(.tint)
                .frame(width: 20)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(item.name)
                    .font(.callout)
                Text(model.sizeBytes(for: item).formattedBytes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if !model.readOnlyMode {
                Button {
                    Task { await model.confirmClean(item) }
                } label: {
                    Text("Clean")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(model.isCleaning)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
