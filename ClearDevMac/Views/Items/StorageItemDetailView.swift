import SwiftUI

struct StorageItemDetailView: View {
    @Environment(AppModel.self) private var model
    let item: StorageItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if model.isScanning {
                    ScanStatusBanner()
                }
                header
                pathRow
                statsGrid
                actions
                educationalSections
                commands
                if let url = item.learnMoreURL {
                    Link(destination: url) {
                        Label("Learn More in Apple Documentation", systemImage: "book")
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(item.name)
    }

    private var measurement: StorageMeasurement? {
        model.measurement(for: item)
    }

    private var exists: Bool {
        measurement?.exists ?? false
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: item.symbolName)
                .font(.system(size: 30))
                .foregroundStyle(.tint)
                .frame(width: 58, height: 58)
                .background(.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(.title2.weight(.semibold))
                Text("Created by \(item.ownerApp)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    RiskBadge(risk: item.risk)
                    if !exists {
                        Text("Not found on this Mac")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.quaternary, in: Capsule())
                    }
                }
                Text(item.risk.shortExplanation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
    }

    private var pathRow: some View {
        HStack(spacing: 8) {
            Text(item.path)
                .font(.callout.monospaced())
                .textSelection(.enabled)
                .lineLimit(1)
                .truncationMode(.middle)
            Spacer()
            Button {
                ClipboardService.copy(item.expandedPath)
            } label: {
                Image(systemName: "document.on.document")
            }
            .buttonStyle(.borderless)
            .help("Copy path")
            .accessibilityLabel("Copy path")
        }
        .padding(10)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    // MARK: - Stats

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 195), spacing: 12)], spacing: 12) {
            StatCell(
                title: String(localized: "Size on Disk", comment: "Stat cell title"),
                value: sizeOnDiskText,
                symbolName: "externaldrive.fill"
            )
            StatCell(
                title: String(localized: "Recoverable", comment: "Stat cell title"),
                value: recoverableText,
                symbolName: "arrow.counterclockwise.circle.fill"
            )
            StatCell(
                title: String(localized: "Last Modified", comment: "Stat cell title"),
                value: lastModifiedText,
                symbolName: "clock.fill"
            )
            StatCell(
                title: String(localized: "Recreation Time", comment: "Stat cell title"),
                value: item.recreationEstimate,
                symbolName: "timer"
            )
        }
    }

    private var sizeOnDiskText: String {
        if model.isMeasuring(item) { return String(localized: "Measuring…", comment: "Placeholder while a folder size is being measured") }
        return exists ? (measurement?.sizeBytes ?? 0).formattedBytes : String(localized: "—", comment: "Placeholder for a value that is not available")
    }

    private var recoverableText: String {
        if model.isMeasuring(item) { return String(localized: "Measuring…", comment: "Placeholder while a folder size is being measured") }
        return exists ? (measurement?.sizeBytes ?? 0).formattedBytes : String(localized: "0 bytes", comment: "Size shown when a folder does not exist")
    }

    private var lastModifiedText: String {
        if model.isMeasuring(item) { return String(localized: "…", comment: "Short placeholder while a value is being measured") }
        guard let date = measurement?.lastModified else { return String(localized: "—", comment: "Placeholder for a value that is not available") }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    // MARK: - Actions

    private var actions: some View {
        HStack(spacing: 10) {
            Button(role: .destructive) {
                model.requestClean(item)
            } label: {
                Label(cleanButtonTitle, systemImage: "trash")
            }
            .buttonStyle(.bordered)
            .tint(.red)
            .disabled(model.readOnlyMode || !exists || model.isCleaning || model.isMeasuring(item))
            .help(cleanHelp)

            Button {
                FinderService.reveal(path: item.expandedPath)
            } label: {
                Label("Open in Finder", systemImage: "folder")
            }
            .disabled(!exists)

            Button {
                ClipboardService.copy(item.cleanCommand)
            } label: {
                Label("Copy Command", systemImage: "document.on.document")
            }
            .help("Copy the clean command to the clipboard")

            if model.isCleaning {
                ProgressView()
                    .controlSize(.small)
            }
            Spacer()
        }
    }

    private var cleanButtonTitle: String {
        item.cleanStrategy == .simctlDeleteUnavailable
            ? String(localized: "Clean Unavailable", comment: "Clean button title for the simctl-delete-unavailable strategy")
            : String(localized: "Clean", comment: "Clean button title")
    }

    private var cleanHelp: String {
        if model.isMeasuring(item) {
            return String(localized: "Wait for the scan to finish measuring this folder.", comment: "Clean button tooltip while measuring")
        }
        if model.readOnlyMode {
            return String(localized: "Read-only mode is on. Turn it off in Settings to clean from the app.", comment: "Clean button tooltip in read-only mode")
        }
        return String(localized: "Review the impact, then clean this folder", comment: "Clean button tooltip in normal state")
    }

    // MARK: - Educational content

    private var educationalSections: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Understand This Folder")
                .font(.title3.weight(.semibold))
                .padding(.bottom, 12)

            VStack(alignment: .leading, spacing: 14) {
                EducationRow(symbolName: "questionmark.circle.fill", title: String(localized: "What is it", comment: "Education row title"), text: item.summary)
                EducationRow(symbolName: "person.crop.circle.fill", title: String(localized: "Who created it", comment: "Education row title"), text: item.createdBy)
                EducationRow(symbolName: "play.circle.fill", title: String(localized: "When it is used", comment: "Education row title"), text: item.whenUsed)
                EducationRow(symbolName: "checkmark.circle.fill", title: String(localized: "When you can delete it", comment: "Education row title"), text: item.whenSafeToDelete, tint: .green)
                EducationRow(symbolName: "xmark.circle.fill", title: String(localized: "When NOT to delete it", comment: "Education row title"), text: item.whenNotToDelete, tint: .red)
                EducationRow(symbolName: "arrow.trianglehead.2.clockwise.rotate.90", title: String(localized: "How macOS recreates it", comment: "Education row title"), text: item.recreationBehavior)
                EducationRow(symbolName: "hammer.circle.fill", title: String(localized: "Impact on your development", comment: "Education row title"), text: item.devImpact, tint: .orange)
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(.separator, lineWidth: 0.5)
            )
        }
    }

    // MARK: - Commands

    private var commands: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Terminal Commands")
                .font(.title3.weight(.semibold))

            CommandBlock(title: String(localized: "Check size", comment: "Command block title"), command: item.sizeCommand)
            CommandBlock(title: String(localized: "Clean", comment: "Command block title"), command: item.cleanCommand)
            ForEach(item.extraCommands) { extra in
                CommandBlock(title: extra.label, command: extra.command)
            }
        }
    }
}

private struct StatCell: View {
    let title: String
    let value: String
    let symbolName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: symbolName)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.callout.weight(.semibold).monospacedDigit())
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, minHeight: 58, alignment: .topLeading)
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
    }
}

private struct EducationRow: View {
    let symbolName: String
    let title: String
    let text: String
    var tint: Color = .accentColor

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbolName)
                .foregroundStyle(tint)
                .frame(width: 20)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(text)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
