import SwiftUI

struct CategoryItemsView: View {
    @Environment(AppModel.self) private var model
    let category: StorageCategory

    var body: some View {
        @Bindable var model = model
        let items = model.items(in: category)

        List(selection: $model.selectedItemID) {
            if model.isScanning {
                Section {
                    ScanStatusBanner()
                        .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
                        .listRowBackground(Color.clear)
                }
            }

            Section {
                ForEach(items) { item in
                    StorageItemRow(item: item)
                        .tag(item.id)
                }
            } footer: {
                Text(category.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .onDeleteCommand {
            guard let selectedID = model.selectedItemID,
                  let selectedItem = StorageCatalog.item(id: selectedID)
            else { return }
            model.requestClean(selectedItem)
        }
        .overlay {
            if items.isEmpty {
                if model.searchText.isEmpty && model.riskFilter == nil {
                    ContentUnavailableView(
                        "No Items",
                        systemImage: category.symbolName,
                        description: Text("Nothing in this category on this Mac.")
                    )
                } else {
                    ContentUnavailableView.search(text: model.searchText)
                }
            }
        }
        .searchable(text: $model.searchText, prompt: "Name, path or app")
        .navigationTitle(category.title)
        .navigationSubtitle(
            model.isScanning
                ? String(localized: "Scanning \(model.scanProgressLabel)…", comment: "Navigation subtitle while scanning a category")
                : model.categoryTotalBytes(category).formattedBytes
        )
        .toolbar {
            ToolbarItem {
                if model.isScanning {
                    HStack(spacing: 6) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Scanning")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            ToolbarItem {
                Menu {
                    Picker("Risk", selection: $model.riskFilter) {
                        Text("All Risk Levels").tag(RiskLevel?.none)
                        ForEach(RiskLevel.allCases) { risk in
                            Label(risk.label, systemImage: risk.symbolName)
                                .tag(RiskLevel?.some(risk))
                        }
                    }
                    Divider()
                    Picker("Sort By", selection: $model.sortOption) {
                        ForEach(SortOption.allCases) { option in
                            Text(option.displayName).tag(option)
                        }
                    }
                } label: {
                    Label(
                        "Filter",
                        systemImage: model.riskFilter == nil
                            ? "line.3.horizontal.decrease.circle"
                            : "line.3.horizontal.decrease.circle.fill"
                    )
                }
                .help("Filter by risk and sort")
            }

            ToolbarItem {
                Button {
                    Task { await model.scanAll() }
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(model.isScanning)
                .help("Measure all folders again")
            }
        }
    }
}
