import AppKit
import CodexAccountMenuBarModel

func menuBarAlertPresentationTests() -> [TestCase] {
    [
        TestCase("MenuBarAlertPresentation raises confirmation above popup menu windows") {
            try await MainActor.run {
                _ = NSApplication.shared
                let window = NSWindow(
                    contentRect: .zero, styleMask: [.titled], backing: .buffered, defer: true
                )
                MenuBarAlertPresentation.prepareWindow(window, above: [.normal, .popUpMenu])
                try expect(
                    window.level.rawValue > NSWindow.Level.popUpMenu.rawValue,
                    "confirmation would still be behind the popup menu"
                )
                try expect(!window.isVisible, "preparing the window unexpectedly displayed it")
            }
        },
        TestCase("MenuBarAlertPresentation handles no visible menu window") {
            try await MainActor.run {
                _ = NSApplication.shared
                let window = NSWindow(
                    contentRect: .zero, styleMask: [.titled], backing: .buffered, defer: true
                )
                MenuBarAlertPresentation.prepareWindow(window, above: [])
                try expect(
                    window.level.rawValue > NSWindow.Level.modalPanel.rawValue,
                    "confirmation lost its modal layer without a menu window"
                )
            }
        },
        TestCase("MenuBarAlertPresentation handles menu windows above standard popup level") {
            try await MainActor.run {
                _ = NSApplication.shared
                let window = NSWindow(
                    contentRect: .zero, styleMask: [.titled], backing: .buffered, defer: true
                )
                let menuLevel = NSWindow.Level(rawValue: NSWindow.Level.popUpMenu.rawValue + 10)
                MenuBarAlertPresentation.prepareWindow(window, above: [.normal, menuLevel, .modalPanel])
                try expect(
                    window.level.rawValue > menuLevel.rawValue,
                    "confirmation stayed below the actual menu window level"
                )
            }
        },
        TestCase("MenuBarAlertPresentation preserves confirmation buttons and cancellation keys") {
            try await MainActor.run {
                _ = NSApplication.shared
                let alert = NSAlert()
                alert.messageText = "계정을 전환할까요?"
                let cancel = alert.addButton(withTitle: "취소")
                cancel.keyEquivalent = "\u{1b}"
                alert.addButton(withTitle: "전환")
                MenuBarAlertPresentation.prepareWindow(alert.window, above: [.popUpMenu])
                try expect(alert.buttons.map(\.title) == ["취소", "전환"], "confirmation choices changed")
                try expect(cancel.keyEquivalent == "\u{1b}", "Escape cancellation key was removed")
                try expect(alert.messageText == "계정을 전환할까요?", "confirmation text changed")
            }
        },
    ]
}
