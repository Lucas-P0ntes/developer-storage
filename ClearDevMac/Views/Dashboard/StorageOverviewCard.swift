import SwiftUI

/// Hero card: volume capacity with a segmented usage bar and key numbers.
struct StorageOverviewCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            if model.isScanning {
                inlineScanStrip
            }
            usageBar
            legend
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    model.isScanning ? AnyShapeStyle(Color.accentColor.opacity(0.45)) : AnyShapeStyle(.separator),
                    lineWidth: model.isScanning ? 1.5 : 0.5
                )
        }
        .animation(.smooth(duration: 0.3), value: model.isScanning)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "internaldrive.fill")
                .font(.title)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(model.volume?.name ?? String(localized: "Startup Disk", comment: "Fallback volume name"))
                    .font(.title3.weight(.semibold))
                if model.isScanning {
                    Text("Scan in progress — numbers may still change")
                        .font(.subheadline)
                        .foregroundStyle(.tint)
                } else if let volume = model.volume {
                    Text("\(volume.totalBytes.formattedBytes) total")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
    }

    private var inlineScanStrip: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                ProgressView()
                    .controlSize(.mini)
                Text("Measuring folders \(model.scanProgressLabel)")
                    .font(.caption.weight(.semibold))
                    .contentTransition(.numericText())
                Spacer()
                Text("\(Int(model.scanFraction * 100))%")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
            ProgressView(value: model.scanFraction)
                .tint(.accentColor)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Scan in progress, \(model.scanProgressLabel) folders, \(Int(model.scanFraction * 100)) percent")
    }

    private var usageBar: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let total = Double(model.volume?.totalBytes ?? 1)
            let used = Double(model.volume?.usedBytes ?? 0)
            let recoverable = min(Double(model.recoverableBytes), used)

            HStack(spacing: 2) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.accentColor.gradient)
                    .frame(width: max(4, width * ((used - recoverable) / total)))
                if recoverable > 0 {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.orange.gradient)
                        .frame(width: max(4, width * (recoverable / total)))
                }
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.green.gradient)
            }
        }
        .frame(height: 14)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .opacity(model.isScanning ? 0.7 : 1)
        .animation(.smooth(duration: 0.5), value: model.recoverableBytes)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var legend: some View {
        HStack(spacing: 28) {
            LegendStat(
                color: .accentColor,
                title: String(localized: "Used", comment: "Storage legend: used space"),
                value: model.volume?.usedBytes.formattedBytes ?? String(localized: "—", comment: "Placeholder for a value that is not available")
            )
            LegendStat(
                color: .green,
                title: String(localized: "Free", comment: "Storage legend: free space"),
                value: model.volume?.freeBytes.formattedBytes ?? String(localized: "—", comment: "Placeholder for a value that is not available")
            )
            LegendStat(
                color: .orange,
                title: String(localized: "Recoverable", comment: "Storage legend: recoverable space"),
                value: model.isScanning && model.scanCompleted < model.scanTotal
                    ? String(localized: "Calculating…", comment: "Placeholder while recoverable space is still being calculated")
                    : model.recoverableBytes.formattedBytes
            )
            Spacer()
        }
    }

    private var accessibilitySummary: String {
        let used = model.volume?.usedBytes.formattedBytes ?? String(localized: "unknown", comment: "Fallback value when disk usage is unknown")
        let free = model.volume?.freeBytes.formattedBytes ?? String(localized: "unknown", comment: "Fallback value when disk usage is unknown")
        if model.isScanning {
            return String(localized: "Scan in progress. Used \(used), free \(free), recoverable still calculating", comment: "Accessibility summary while scanning")
        }
        return String(localized: "Used \(used), free \(free), recoverable \(model.recoverableBytes.formattedBytes)", comment: "Accessibility summary of disk usage")
    }
}

private struct LegendStat: View {
    let color: Color
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
    }
}
