import SwiftUI

/// Terminal command with Copy and Run in Terminal actions.
struct CommandBlock: View {
    let title: String
    let command: String

    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(alignment: .center, spacing: 8) {
                Text(command)
                    .font(.callout.monospaced())
                    .textSelection(.enabled)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    ClipboardService.copy(command)
                    withAnimation(.smooth) { copied = true }
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        withAnimation(.smooth) { copied = false }
                    }
                } label: {
                    Image(systemName: copied ? "checkmark" : "document.on.document")
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.borderless)
                .help("Copy command")
                .accessibilityLabel("Copy command")

                Button {
                    TerminalService.run(command: command)
                } label: {
                    Image(systemName: "apple.terminal")
                }
                .buttonStyle(.borderless)
                .help("Run in Terminal")
                .accessibilityLabel("Run in Terminal")
            }
            .padding(10)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

#Preview {
    CommandBlock(
        title: "Clean command",
        command: "rm -rf ~/Library/Developer/Xcode/DerivedData/*"
    )
    .padding()
    .frame(width: 420)
}
