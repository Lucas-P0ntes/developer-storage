import SwiftUI

/// The ⌘K command palette: a searchable list of every navigation and item
/// action already available elsewhere in the app (sidebar, context menus,
/// toolbar buttons), collected in one keyboard-first place.
struct CommandPaletteView: View {
    @Environment(AppModel.self) private var model

    @State private var query = ""
    @State private var selectedCommandID: String?
    @FocusState private var isSearchFieldFocused: Bool

    private var filteredCommands: [PaletteCommand] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        return CommandPaletteBuilder.commands(for: model).filter { $0.matches(trimmed) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Type a command or search…", text: $query)
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .focused($isSearchFieldFocused)
                    .onSubmit {
                        runSelectedOrFirstCommand()
                    }
            }
            .padding(14)

            Divider()

            if filteredCommands.isEmpty {
                ContentUnavailableView.search(text: query)
                    .frame(maxWidth: .infinity, minHeight: 220)
            } else {
                List(filteredCommands, selection: $selectedCommandID) { command in
                    CommandPaletteRow(command: command)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            run(command)
                        }
                }
                .listStyle(.plain)
                .frame(minHeight: 320, maxHeight: 380)
            }
        }
        .frame(width: 560)
        .onAppear {
            selectedCommandID = filteredCommands.first?.id
            isSearchFieldFocused = true
        }
        .onChange(of: query) {
            selectedCommandID = filteredCommands.first?.id
        }
    }

    private func runSelectedOrFirstCommand() {
        if let selectedCommandID, let command = filteredCommands.first(where: { $0.id == selectedCommandID }) {
            run(command)
        } else if let first = filteredCommands.first {
            run(first)
        }
    }

    private func run(_ command: PaletteCommand) {
        model.isCommandPaletteVisible = false
        command.action()
    }
}

private struct CommandPaletteRow: View {
    let command: PaletteCommand

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: command.symbolName)
                .foregroundStyle(.tint)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(command.title)
                if let subtitle = command.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }
}
