import AppKit
import Foundation

/// Marketing identity and public links (open source / sponsorship).
enum AppInfo {
    static let githubUser = "Lucas-P0ntes"
    static let githubRepository = "developer-storage"

    static var sourceCodeURL: URL {
        URL(string: "https://github.com/\(githubUser)/\(githubRepository)")!
    }

    static var sponsorsURL: URL {
        URL(string: "https://github.com/sponsors/\(githubUser)")!
    }

    static var versionLabel: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        return "\(version) (\(build))"
    }

    @MainActor
    static func open(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
}
