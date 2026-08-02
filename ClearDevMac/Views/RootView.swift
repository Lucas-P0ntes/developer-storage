import SwiftUI
import UniformTypeIdentifiers

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model

        NavigationSplitView {
            SidebarView(selection: $model.sidebarSelection)
                .navigationSplitViewColumnWidth(min: 200, ideal: 230)
        } content: {
            contentColumn
                .navigationSplitViewColumnWidth(min: 380, ideal: 470)
        } detail: {
            detailColumn
        }
        .task {
            await model.scanAll()
        }
        .sheet(item: $model.itemPendingClean) { item in
            CleanConfirmationSheet(item: item)
        }
        .alert(
            "Clean Failed",
            isPresented: Binding(
                get: { model.cleanErrorMessage != nil },
                set: { if !$0 { model.cleanErrorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.cleanErrorMessage ?? "")
        }
        .overlay(alignment: .bottom) {
            if let result = model.lastCleanResult {
                CleanResultCard(result: result)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.smooth(duration: 0.35), value: model.lastCleanResult?.id)
        .sheet(isPresented: $model.isCommandPaletteVisible) {
            CommandPaletteView()
        }
        .fileExporter(
            isPresented: Binding(
                get: { model.pendingExportFormat != nil },
                set: { if !$0 { model.pendingExportFormat = nil } }
            ),
            document: exportDocument,
            contentType: model.pendingExportFormat?.contentType ?? .json,
            defaultFilename: "developer-storage-report"
        ) { _ in
            model.pendingExportFormat = nil
        }
    }

    private var exportDocument: ExportDocument? {
        guard let format = model.pendingExportFormat else { return nil }
        let report = ExportService.buildReport(from: model)
        let data: Data
        switch format {
        case .json: data = ExportService.json(from: report)
        case .csv: data = ExportService.csv(from: report)
        }
        return ExportDocument(data: data)
    }

    @ViewBuilder
    private var contentColumn: some View {
        switch model.sidebarSelection {
        case .dashboard, nil:
            DashboardView()
        case let .category(category):
            CategoryItemsView(category: category)
        case .history:
            CleaningHistoryView()
        case .settings:
            SettingsView()
        }
    }

    @ViewBuilder
    private var detailColumn: some View {
        if let item = model.selectedItem {
            StorageItemDetailView(item: item)
        } else {
            ContentUnavailableView(
                "Select an Item",
                systemImage: "sidebar.right",
                description: Text("Choose a folder to see what it is, who created it and whether it is safe to clean.")
            )
        }
    }
}
