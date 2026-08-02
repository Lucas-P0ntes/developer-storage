import SwiftUI

/// Prominent banner shown while folder sizes are being measured.
struct ScanStatusBanner: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ProgressView()
                    .controlSize(.small)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Scanning storage…")
                        .font(.headline)
                    Text("Measuring known developer folders. Sizes update as each folder finishes.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Text(model.scanProgressLabel)
                    .font(.title3.weight(.semibold).monospacedDigit())
                    .contentTransition(.numericText())
                    .accessibilityLabel("\(model.scanCompleted) of \(model.scanTotal) folders scanned")
            }

            ProgressView(value: model.scanFraction)
                .tint(.accentColor)
                .animation(.smooth(duration: 0.25), value: model.scanCompleted)

            if !model.pendingScanItemNames.isEmpty {
                Text("Still measuring: \(model.pendingScanItemNames.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .contentTransition(.opacity)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.tint.opacity(0.35), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Scanning storage, \(model.scanProgressLabel) folders complete")
    }
}
