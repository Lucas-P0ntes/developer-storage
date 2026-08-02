import SwiftUI

/// Card shown after a successful clean, comparing the item size and overall disk usage before and after.
struct CleanResultCard: View {
    @Environment(AppModel.self) private var model
    let result: CleanResult

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            Divider()
            BeforeAfterRow(
                title: String(localized: "\(result.itemName) size", comment: "Before/after row title: item size"),
                before: result.sizeBefore,
                after: result.sizeAfter
            )
            BeforeAfterRow(
                title: String(localized: "Disk used", comment: "Before/after row title: overall disk used space"),
                before: result.volumeUsedBefore,
                after: result.volumeUsedAfter
            )
            Button("Rescan All") {
                model.lastCleanResult = nil
                Task { await model.scanAll() }
            }
            .buttonStyle(.borderless)
        }
        .padding(16)
        .frame(width: 320)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
        .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
        .padding(.bottom, 16)
        .task(id: result.id) {
            try? await Task.sleep(for: .seconds(8))
            if model.lastCleanResult?.id == result.id {
                model.lastCleanResult = nil
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .font(.title3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(String(localized: "\(result.itemName) cleaned", comment: "Clean result card title, e.g. 'DerivedData cleaned'"))
                    .font(.callout.weight(.semibold))
                Text(String(localized: "\(result.bytesFreed.formattedBytes) freed", comment: "Clean result card subtitle: amount of space freed"))
                    .font(.caption)
                    .foregroundStyle(.green)
            }
            Spacer()
            Button {
                model.lastCleanResult = nil
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Dismiss", comment: "Accessibility label to dismiss the clean result card"))
        }
    }
}

private struct BeforeAfterRow: View {
    let title: String
    let before: Int64
    let after: Int64

    var body: some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            HStack(spacing: 6) {
                Text(before.formattedBytes)
                    .strikethrough(before != after)
                    .foregroundStyle(before != after ? .secondary : .primary)
                if before != after {
                    Image(systemName: "arrow.right")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    Text(after.formattedBytes)
                        .foregroundStyle(.primary)
                }
            }
            .font(.caption.weight(.medium))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            String(
                localized: "\(title): \(before.formattedBytes) before, \(after.formattedBytes) after",
                comment: "Accessibility label for a before/after comparison row"
            )
        )
    }
}
