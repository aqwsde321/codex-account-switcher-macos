import CodexAccountCore
import Foundation

func claudeUsageTests() -> [TestCase] {
    [
        TestCase("Claude usage parses subscription windows and reset dates") {
            let status = Data(#"{"loggedIn":true,"email":"user@example.com","subscriptionType":"pro"}"#.utf8)
            let text = """
                You are currently using your subscription to power your Claude Code usage

                Current session: 10% used · resets Sep 28 at 2:29am (Asia/Seoul)
                Current week (all models): 48% used · resets Sep 30 at 10:59pm (Asia/Seoul)
                """
            let output = try JSONSerialization.data(withJSONObject: [
                "is_error": false,
                "local_command": "usage",
                "result": text,
            ])
            let now = ISO8601DateFormatter().date(from: "2026-09-27T00:00:00Z")!
            let snapshot = try ClaudeUsageParser.parse(
                authStatus: status,
                usageOutput: output,
                now: now
            )
            try expect(snapshot.email == "user@example.com", "Claude email should match auth status")
            try expect(snapshot.plan == "pro", "Claude plan should match auth status")
            try expect(snapshot.windows.map(\.remainingPercent) == [90, 52], "remaining percentages should invert used percentages")
            let expectedReset = ISO8601DateFormatter().date(from: "2026-09-27T17:29:00Z")
            try expect(snapshot.windows[0].resetsAt == expectedReset, "session reset should use Asia/Seoul time")
        },
        TestCase("Claude usage rejects signed-out status") {
            let status = Data(#"{"loggedIn":false}"#.utf8)
            try expectError(ClaudeUsageError.signedOut, "signed-out status must not show cached usage") {
                _ = try ClaudeUsageParser.parse(authStatus: status, usageOutput: Data())
            }
        },
        TestCase("Claude usage detects signed-out CLI exit and skips usage request") {
            let directory = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: directory) }
            let executable = directory.appendingPathComponent("claude")
            let script = #"""
                #!/bin/sh
                if [ "$1" = "auth" ] && [ "$2" = "status" ]; then
                    printf '%s\n' '{"loggedIn":false,"authMethod":"none"}'
                    exit 1
                fi
                touch "$0.usage-called"
                exit 9
                """#
            try script.write(to: executable, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: executable.path)
            try await expectAsyncError(ClaudeUsageError.signedOut, "exit 1 should report login required") {
                _ = try await ClaudeUsageProbe.read(executableURL: executable)
            }
            try expect(
                !FileManager.default.fileExists(atPath: executable.path + ".usage-called"),
                "signed-out CLI must not receive a usage request"
            )
        },
        TestCase("Claude usage rejects cost-only and malformed authentication responses") {
            try expectError(ClaudeUsageError.invalidResponse, "malformed auth must not imply login") {
                try ClaudeUsageParser.validateAuthStatus(Data(#"{"email":"cached@example.com"}"#.utf8))
            }
            let output = try JSONSerialization.data(withJSONObject: [
                "is_error": false,
                "local_command": "usage",
                "result": "Total cost: $0.0000\nUsage: 0 input, 0 output",
            ])
            try expectError(ClaudeUsageError.noLimits, "session cost must not become subscription quota") {
                _ = try ClaudeUsageParser.parse(
                    authStatus: Data(#"{"loggedIn":true}"#.utf8), usageOutput: output
                )
            }
        },
    ]
}
