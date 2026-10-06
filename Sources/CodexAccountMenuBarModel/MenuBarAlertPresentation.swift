import AppKit

public enum MenuBarAlertPresentation {
    @MainActor
    public static func prepareWindow(
        _ window: NSWindow,
        above visibleWindowLevels: [NSWindow.Level]
    ) {
        let highestLevel = max(
            NSWindow.Level.popUpMenu.rawValue,
            visibleWindowLevels.map(\.rawValue).max() ?? NSWindow.Level.normal.rawValue
        )
        window.level = NSWindow.Level(rawValue: highestLevel + 1)
    }

    @MainActor
    public static func runModal(_ alert: NSAlert) -> NSApplication.ModalResponse {
        let window = alert.window
        let originalLevel = window.level
        let visibleLevels = NSApp.windows
            .filter { $0 !== window && $0.isVisible }
            .map(\.level)
        prepareWindow(window, above: visibleLevels)
        defer { window.level = originalLevel }
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        return alert.runModal()
    }
}
