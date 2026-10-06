import Foundation

public struct WorkStatusPresentation: Equatable, Sendable {
    public let summary: String
    public let details: String?

    public init?(message: String?) {
        guard let message else { return nil }
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let lines = trimmed.components(separatedBy: .newlines)
        summary = lines[0]
        let remaining = lines.dropFirst().joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        details = remaining.isEmpty ? nil : remaining
    }
}
