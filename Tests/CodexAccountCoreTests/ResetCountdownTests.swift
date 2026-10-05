import Foundation
import CodexAccountMenuBarModel

func resetCountdownTests() -> [TestCase] {
    [
        TestCase("MenuBarViewModel countdown handles day hour and expired boundaries") {
            let now = Date(timeIntervalSince1970: 1_000_000)
            let cases: [(TimeInterval, String)] = [
                (604_800, "7d"),
                (604_799, "6d23h"),
                (604_740, "6d23h"),
                (90_000, "1d1h"),
                (89_999, "1d"),
                (86_400, "1d"),
                (86_399, "24h"),
                (18_000, "5h"),
                (3_601, "2h"),
                (3_600, "1h"),
                (3_599, "60m"),
                (60, "1m"),
                (1, "1m"),
                (0, "0m"),
                (-60, "0m"),
            ]
            for (seconds, expected) in cases {
                try expect(
                    MenuBarViewModel.resetCountdownLabel(resetAt: now.addingTimeInterval(seconds), now: now) == expected,
                    "countdown for \(seconds) seconds did not match \(expected)"
                )
            }
            try expect(
                MenuBarViewModel.resetCountdownLabel(resetAt: nil, now: now) == nil,
                "missing reset time produced a countdown"
            )
        },
    ]
}
