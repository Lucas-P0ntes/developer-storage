import Foundation

/// Builds the flat, searchable list of actions shown in the command palette (⌘K).
/// Every command reuses an action that already exists elsewhere in the app
/// (sidebar navigation, `StorageItemRow`'s context menu, or a toolbar button) —
/// the palette is only a new entry point, not new business logic.
enum CommandPaletteBuilder {
    @MainActor
    static func commands(for model: AppModel) -> [PaletteCommand] {
        navigationCommands(for: model) + itemCommands(for: model) + globalCommands(for: model)
    }

    @MainActor
    private static func navigationCommands(for model: AppModel) -> [PaletteCommand] {
        var commands: [PaletteCommand] = [
            PaletteCommand(
                id: "nav-dashboard",
                title: String(localized: "Go to Dashboard", comment: "Command palette: navigate to the dashboard"),
                symbolName: "internaldrive"
            ) {
                model.sidebarSelection = .dashboard
            },
            PaletteCommand(
                id: "nav-history",
                title: String(localized: "Go to History", comment: "Command palette: navigate to cleaning history"),
                symbolName: "clock.arrow.circlepath"
            ) {
                model.sidebarSelection = .history
            },
            PaletteCommand(
                id: "nav-settings",
                title: String(localized: "Go to Settings", comment: "Command palette: navigate to settings"),
                symbolName: "gearshape"
            ) {
                model.sidebarSelection = .settings
            },
        ]

        for category in StorageCategory.allCases {
            commands.append(
                PaletteCommand(
                    id: "nav-category-\(category.rawValue)",
                    title: String(localized: "Go to \(category.title)", comment: "Command palette: navigate to a sidebar category"),
                    symbolName: category.symbolName
                ) {
                    model.sidebarSelection = .category(category)
                }
            )
        }

        return commands
    }

    @MainActor
    private static func itemCommands(for model: AppModel) -> [PaletteCommand] {
        var commands: [PaletteCommand] = []

        for item in StorageCatalog.items {
            let exists = model.measurement(for: item)?.exists ?? true

            if !model.readOnlyMode && exists {
                commands.append(
                    PaletteCommand(
                        id: "clean-\(item.id)",
                        title: cleanTitle(for: item),
                        subtitle: item.name,
                        symbolName: "trash",
                        keywords: "\(item.name) \(item.path)"
                    ) {
                        model.requestClean(item)
                    }
                )
            }

            if exists {
                commands.append(
                    PaletteCommand(
                        id: "reveal-\(item.id)",
                        title: String(localized: "Open in Finder", comment: "Open in Finder button/menu title"),
                        subtitle: item.name,
                        symbolName: "folder",
                        keywords: "\(item.name) \(item.path)"
                    ) {
                        FinderService.reveal(path: item.expandedPath)
                    }
                )
            }

            commands.append(
                PaletteCommand(
                    id: "copy-path-\(item.id)",
                    title: String(localized: "Copy path", comment: "Copy path button/menu title"),
                    subtitle: item.path,
                    symbolName: "document.on.document",
                    keywords: "\(item.name) \(item.path)"
                ) {
                    ClipboardService.copy(item.expandedPath)
                }
            )

            commands.append(
                PaletteCommand(
                    id: "copy-command-\(item.id)",
                    title: String(localized: "Copy Command", comment: "Copy Command button/menu title"),
                    subtitle: item.name,
                    symbolName: "terminal",
                    keywords: "\(item.name) \(item.cleanCommand)"
                ) {
                    ClipboardService.copy(item.cleanCommand)
                }
            )
        }

        return commands
    }

    /// Mirrors `StorageItemRow`'s `cleanButtonTitle` so the palette and the context menu
    /// always agree on how a clean action is labeled.
    private static func cleanTitle(for item: StorageItem) -> String {
        item.cleanStrategy == .simctlDeleteUnavailable
            ? String(localized: "Clean Unavailable", comment: "Clean button title for the simctl-delete-unavailable strategy")
            : String(localized: "Clean", comment: "Clean button title")
    }

    @MainActor
    private static func globalCommands(for model: AppModel) -> [PaletteCommand] {
        [
            PaletteCommand(
                id: "scan-again",
                title: String(localized: "Scan Again", comment: "Command palette: measure all known folders again"),
                symbolName: "arrow.clockwise"
            ) {
                Task { await model.scanAll() }
            },
            PaletteCommand(
                id: "export-json",
                title: String(localized: "Export as JSON…"),
                symbolName: "square.and.arrow.up"
            ) {
                model.pendingExportFormat = .json
            },
            PaletteCommand(
                id: "export-csv",
                title: String(localized: "Export as CSV…"),
                symbolName: "square.and.arrow.up"
            ) {
                model.pendingExportFormat = .csv
            },
        ]
    }
}
