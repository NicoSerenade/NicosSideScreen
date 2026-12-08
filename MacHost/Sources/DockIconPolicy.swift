import AppKit

/// Fork change: the app lives in the menu bar.
///
/// The Dock icon (and the app menu at the top of the screen) only appears while
/// a normal window — Settings, the QR window… — is open or minimized. When the
/// last one closes, the app goes back to being menu-bar-only (`.accessory`).
///
/// Why not just `.accessory` forever: windows of an accessory app can open
/// behind other apps and lose the Edit menu (⌘C / ⌘V in text fields), and a
/// minimized window would have nowhere to come back from. Switching to
/// `.regular` only while a window is up keeps all of that working.
final class DockIconPolicy {
    static let shared = DockIconPolicy()

    private var observers: [NSObjectProtocol] = []

    func start() {
        let center = NotificationCenter.default
        let refreshNow: [Notification.Name] = [
            NSWindow.didBecomeKeyNotification,
            NSWindow.didBecomeMainNotification,
            NSWindow.didMiniaturizeNotification,
            NSWindow.didDeminiaturizeNotification,
        ]
        for name in refreshNow {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.update()
            })
        }
        // During willClose the window still counts as visible, so check again
        // on the next turn of the run loop, once it is really gone.
        observers.append(center.addObserver(forName: NSWindow.willCloseNotification, object: nil, queue: .main) { [weak self] _ in
            DispatchQueue.main.async { self?.update() }
        })
        update()
    }

    /// A "user window" is a titled window that is on screen or minimized.
    /// Menu bar dropdowns, alerts and other panels don't count.
    private var hasUserWindow: Bool {
        NSApp.windows.contains { window in
            window.styleMask.contains(.titled)
                && !(window is NSPanel)
                && (window.isVisible || window.isMiniaturized)
        }
    }

    func update() {
        let wanted: NSApplication.ActivationPolicy = hasUserWindow ? .regular : .accessory
        guard NSApp.activationPolicy() != wanted else { return }
        NSApp.setActivationPolicy(wanted)
        if wanted == .regular {
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
