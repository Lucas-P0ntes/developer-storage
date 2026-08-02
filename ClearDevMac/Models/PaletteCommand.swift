import Foundation

/// A single, searchable action shown in the command palette (⌘K).
/// Commands never contain new business logic — they just call into
/// `AppModel` or the existing services, the same way toolbar buttons
/// and context menu items already do.
struct PaletteCommand: Identifiable {
    let id: String
    let title: String
    let subtitle: String?
    let symbolName: String
    /// Extra terms matched during search but not shown in the row (e.g. the item's path).
    let keywords: String
    let action: @MainActor () -> Void

    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        symbolName: String,
        keywords: String = "",
        action: @escaping @MainActor () -> Void
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.keywords = keywords
        self.action = action
    }

    /// Whether this command matches a (possibly empty) search query.
    func matches(_ query: String) -> Bool {
        guard !query.isEmpty else { return true }
        return title.localizedCaseInsensitiveContains(query)
            || (subtitle?.localizedCaseInsensitiveContains(query) ?? false)
            || keywords.localizedCaseInsensitiveContains(query)
    }
}
