import SwiftUI

struct SidebarView: View {
    @Environment(AppModel.self) private var model
    @Binding var selection: SidebarSelection?

    var body: some View {
        List(selection: $selection) {
            Section("Storage") {
                Label("Dashboard", systemImage: "internaldrive")
                    .tag(SidebarSelection.dashboard)
                Label("History", systemImage: "clock.arrow.circlepath")
                    .tag(SidebarSelection.history)
            }

            Section("Library") {
                ForEach(StorageCategory.allCases) { category in
                    Label(category.title, systemImage: category.symbolName)
                        .badge(badgeText(for: category))
                        .tag(SidebarSelection.category(category))
                }
            }

            Section {
                Label("Settings", systemImage: "gearshape")
                    .tag(SidebarSelection.settings)
            }
        }
        .listStyle(.sidebar)
    }

    private func badgeText(for category: StorageCategory) -> Text? {
        let bytes = model.categoryTotalBytes(category)
        guard bytes > 0 else { return nil }
        return Text(bytes.formattedBytes)
    }
}
