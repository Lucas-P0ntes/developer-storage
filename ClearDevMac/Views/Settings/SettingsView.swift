import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var showingClearHistoryConfirmation = false

    var body: some View {
        @Bindable var model = model

        Form {
            Section {
                Toggle("Read-only mode", isOn: $model.readOnlyMode)
                Text("When on, the app never deletes anything. You can still inspect folders, copy commands and run them yourself in Terminal.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Cleaning")
            }

            Section {
                Toggle("Show in menu bar", isOn: $model.showMenuBarExtra)
                Text("Adds a menu bar icon with recoverable space and quick, one-tap cleaning for the safest folders.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Menu Bar")
            }

            Section {
                LabeledContent("Full Disk Access") {
                    HStack(spacing: 8) {
                        Image(systemName: model.hasFullDiskAccess
                            ? "checkmark.circle.fill"
                            : "exclamationmark.triangle.fill")
                            .foregroundStyle(model.hasFullDiskAccess ? .green : .orange)
                        Text(model.hasFullDiskAccess ? "Granted" : "Not granted")
                    }
                }
                HStack {
                    Button("Open System Settings") {
                        PermissionService.openFullDiskAccessSettings()
                    }
                    Button("Check Again") {
                        model.recheckPermissions()
                    }
                }
            } header: {
                Text("Permissions")
            } footer: {
                Text("Full Disk Access lets the app measure every folder accurately. Without it, some sizes may be incomplete.")
            }

            Section {
                LabeledContent("Last scan") {
                    if let date = model.lastScanDate {
                        Text(date, format: .relative(presentation: .named))
                    } else {
                        Text("Never")
                    }
                }
                Button {
                    Task { await model.scanAll() }
                } label: {
                    Label("Rescan All Folders", systemImage: "arrow.clockwise")
                }
                .disabled(model.isScanning)

                LabeledContent("Cleaning history") {
                    Text("\(model.historyEntries.count) entries")
                        .foregroundStyle(.secondary)
                }
                Button(role: .destructive) {
                    showingClearHistoryConfirmation = true
                } label: {
                    Label("Clear History", systemImage: "trash")
                }
                .disabled(model.historyEntries.isEmpty)
            } header: {
                Text("Data")
            }

            Section {
                Button {
                    AppInfo.open(AppInfo.sponsorsURL)
                } label: {
                    Label("Support the Developer", systemImage: "heart.fill")
                }
                Text("Developer Storage is free and open source. If it helped free space on your Mac, you can support continued development on GitHub Sponsors.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Support")
            }

            Section {
                LabeledContent("Version") {
                    Text(AppInfo.versionLabel)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
                Button {
                    AppInfo.open(AppInfo.sourceCodeURL)
                } label: {
                    Label("View Source on GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
                }
                Text("Developer Storage is an educational storage explorer for Apple and Android developers. It explains what each folder is before letting you clean it. Deletions are permanent — always read the impact first.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Text("Distributed outside the Mac App Store (Developer ID + notarization). Full Disk Access is required for accurate scans. Source is available under the MIT License.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            } header: {
                Text("About")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
        .confirmationDialog(
            "Clear cleaning history?",
            isPresented: $showingClearHistoryConfirmation,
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
}
