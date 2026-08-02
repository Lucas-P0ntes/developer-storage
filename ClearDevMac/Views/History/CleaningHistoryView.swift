import SwiftUI

/// Full, persisted log of every clean the app has performed.
struct CleaningHistoryView: View {
    @Environment(AppModel.self) private var model
    @State private var showingClearConfirmation = false

    var body: some View {
        Group {
            if model.historyEntries.isEmpty {
                ContentUnavailableView(
                    "No Cleanups Yet",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("Folders you clean will be logged here, along with how much space each one freed.")
                )
            } else {
                List {
                    ForEach(groupedEntries, id: \.0) { title, entries in
                        Section(title) {
                            ForEach(entries) { entry in
                                HistoryRow(entry: entry)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Cleaning History")
        .toolbar {
            ToolbarItem {
                Button(role: .destructive) {
                    showingClearConfirmation = true
                } label: {
                    Label("Clear History", systemImage: "trash")
                }
                .disabled(model.historyEntries.isEmpty)
                .help("Delete the recorded cleaning history. This does not undo any cleans.")
            }
        }
        .confirmationDialog(
            "Clear cleaning history?",
            isPresented: $showingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear History", role: .destructive) {
                model.clearHistory()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This only clears the log. It does not undo any cleans or restore any files.")
        }
    }

    private var groupedEntries: [(String, [CleaningHistoryEntry])] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: model.historyEntries) { entry in
            calendar.startOfDay(for: entry.cleanedAt)
        }
        return groups.keys.sorted(by: >).map { day in
            (sectionTitle(for: day), (groups[day] ?? []).sorted { $0.cleanedAt > $1.cleanedAt })
        }
    }

    private func sectionTitle(for day: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) {
            return String(localized: "Today", comment: "History section header: today")
        } else if calendar.isDateInYesterday(day) {
            return String(localized: "Yesterday", comment: "History section header: yesterday")
        } else {
            return day.formatted(date: .abbreviated, time: .omitted)
        }
    }
}
