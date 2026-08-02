import SwiftUI

/// Compact preview of the most recent cleans, with a link to the full history.
struct RecentCleaningsCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Cleanups")
                    .font(.title3.weight(.semibold))
                Spacer()
                if !model.historyEntries.isEmpty {
                    Button("See All") {
                        model.sidebarSelection = .history
                    }
                    .buttonStyle(.borderless)
                    .font(.callout)
                }
            }

            if model.historyEntries.isEmpty {
                Text("Nothing cleaned yet. Folders you clean will show up here.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(model.recentHistory().enumerated()), id: \.element.id) { index, entry in
                        if index > 0 {
                            Divider()
                        }
                        HistoryRow(entry: entry)
                    }
                }
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
    }
}
