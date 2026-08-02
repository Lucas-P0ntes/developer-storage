import Foundation

enum ShellCommandError: LocalizedError {
    case failed(command: String, output: String)

    var errorDescription: String? {
        switch self {
        case let .failed(command, output):
            String(localized: "'\(command)' failed: \(output.trimmingCharacters(in: .whitespacesAndNewlines))", comment: "Shell command error, includes the failing command and its output")
        }
    }
}

/// Runs a fixed executable with arguments (never a user-editable shell string).
enum ShellCommandService {
    @discardableResult
    static func run(_ executable: String, arguments: [String]) async throws -> String {
        let work: @Sendable () throws -> String = {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: executable)
            process.arguments = arguments

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe

            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()

            let output = String(data: data, encoding: .utf8) ?? ""
            guard process.terminationStatus == 0 else {
                let command = "\(executable) \(arguments.joined(separator: " "))"
                throw ShellCommandError.failed(command: command, output: output)
            }
            return output
        }
        return try await Task.detached(priority: .userInitiated) { try work() }.value
    }
}
