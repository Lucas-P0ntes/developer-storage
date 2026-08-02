import SwiftUI

/// Educational confirmation shown before any deletion.
struct CleanConfirmationSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let item: StorageItem

    @State private var understoodImpact = false

    private var requiresAcknowledgement: Bool {
        item.risk != .safe
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: "trash.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(.red)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Clean \(item.name)?")
                        .font(.title3.weight(.semibold))
                    RiskBadge(risk: item.risk)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                InfoLine(title: String(localized: "What will be removed", comment: "Clean confirmation info line title"), text: whatWillBeRemoved)
                InfoLine(title: String(localized: "Estimated space freed", comment: "Clean confirmation info line title"), text: model.sizeBytes(for: item).formattedBytes)
                InfoLine(title: String(localized: "Impact", comment: "Clean confirmation info line title"), text: item.devImpact)
                InfoLine(title: String(localized: "Does the system recreate it?", comment: "Clean confirmation info line title"), text: item.recreationBehavior)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            if requiresAcknowledgement {
                Toggle(isOn: $understoodImpact) {
                    Text("I understand the impact and want to delete this data")
                        .font(.callout)
                }
                .toggleStyle(.checkbox)
            }

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button(role: .destructive) {
                    let target = item
                    dismiss()
                    Task { await model.confirmClean(target) }
                } label: {
                    Text("Clean")
                        .frame(minWidth: 64)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .disabled(requiresAcknowledgement && !understoodImpact)
            }
        }
        .padding(24)
        .frame(width: 480)
    }

    private var whatWillBeRemoved: String {
        switch item.cleanStrategy {
        case .contentsOfDirectory:
            String(localized: "Everything inside \(item.path) (the folder itself is kept).", comment: "Clean confirmation: contents-of-directory strategy")
        case .removeDirectory:
            String(localized: "The folder \(item.path) and everything inside it.", comment: "Clean confirmation: remove-directory strategy")
        case .simctlDeleteUnavailable:
            String(localized: "Only simulators that are unavailable to the current Xcode (via xcrun simctl delete unavailable).", comment: "Clean confirmation: simctl-delete-unavailable strategy")
        case let .contentsMatchingPrefix(prefix):
            String(localized: "Only folders inside \(item.path) whose names start with “\(prefix)” (other siblings are left untouched).", comment: "Clean confirmation: contents-matching-prefix strategy")
        }
    }
}

private struct InfoLine: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(text)
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
