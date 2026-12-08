import AppKit
import ApplicationServices

/// Fork: brings every window on the tablet's virtual display back to the Mac
/// when streaming stops.
///
/// macOS normally moves windows off a display that goes away, but windows left
/// on the (invisible) tablet display could stay stranded there, and apps kept
/// reopening on it. So Stop first moves them onto the main display itself,
/// keeping each window's relative position, and only then removes the display.
///
/// Moving another app's windows goes through the Accessibility API, so this
/// needs the same Accessibility permission as touch control. Without it,
/// it does nothing and macOS's own handling applies.
enum WindowGatherer {
    /// Moves the windows on `displayID` to the main display. Returns how many
    /// were moved.
    @discardableResult
    static func gatherWindows(from displayID: CGDirectDisplayID) -> Int {
        guard AXIsProcessTrusted() else {
            debugLog("WindowGatherer: no Accessibility permission — leaving windows to macOS")
            return 0
        }
        let source = CGDisplayBounds(displayID)
        guard !source.isEmpty, let target = mainVisibleArea() else { return 0 }

        var moved = 0
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            let axApp = AXUIElementCreateApplication(app.processIdentifier)
            // A frozen app must not stall Stop.
            AXUIElementSetMessagingTimeout(axApp, 0.5)
            for window in windows(of: axApp) {
                guard let frame = frame(of: window),
                      source.contains(CGPoint(x: frame.midX, y: frame.midY)),
                      !isFullScreen(window) else { continue }
                if move(window, to: newOrigin(for: frame, from: source, to: target)) {
                    moved += 1
                }
            }
        }
        debugLog("WindowGatherer: moved \(moved) window(s) back to the main display")
        return moved
    }

    /// Where `frame` lands: the same relative spot on the target area,
    /// nudged so the window stays fully on screen when it fits.
    private static func newOrigin(for frame: CGRect, from source: CGRect, to target: CGRect) -> CGPoint {
        let relX = (frame.minX - source.minX) / max(source.width, 1)
        let relY = (frame.minY - source.minY) / max(source.height, 1)
        var x = target.minX + relX * target.width
        var y = target.minY + relY * target.height
        x = min(max(x, target.minX), max(target.minX, target.maxX - frame.width))
        y = min(max(y, target.minY), max(target.minY, target.maxY - frame.height))
        return CGPoint(x: x, y: y)
    }

    /// The main display minus the menu bar and Dock, in the top-left-origin
    /// coordinates the Accessibility API uses.
    private static func mainVisibleArea() -> CGRect? {
        // screens[0] is the screen with the menu bar; AppKit measures from
        // its bottom-left corner, Accessibility from its top-left.
        guard let primary = NSScreen.screens.first else { return nil }
        let visible = primary.visibleFrame
        return CGRect(x: visible.minX,
                      y: primary.frame.maxY - visible.maxY,
                      width: visible.width,
                      height: visible.height)
    }

    // MARK: - Accessibility helpers

    private static func windows(of app: AXUIElement) -> [AXUIElement] {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value) == .success else { return [] }
        return value as? [AXUIElement] ?? []
    }

    private static func frame(of window: AXUIElement) -> CGRect? {
        var positionRef: CFTypeRef?
        var sizeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionRef) == .success,
              AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeRef) == .success,
              let positionRef, let sizeRef,
              CFGetTypeID(positionRef) == AXValueGetTypeID(),
              CFGetTypeID(sizeRef) == AXValueGetTypeID() else { return nil }
        var position = CGPoint.zero
        var size = CGSize.zero
        // swiftlint:disable force_cast
        guard AXValueGetValue(positionRef as! AXValue, .cgPoint, &position),
              AXValueGetValue(sizeRef as! AXValue, .cgSize, &size) else { return nil }
        // swiftlint:enable force_cast
        return CGRect(origin: position, size: size)
    }

    /// Full-screen windows live in their own Space and can't be moved by
    /// position; macOS returns them to the Mac when the display goes away.
    private static func isFullScreen(_ window: AXUIElement) -> Bool {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, "AXFullScreen" as CFString, &value) == .success else { return false }
        return (value as? Bool) ?? false
    }

    private static func move(_ window: AXUIElement, to origin: CGPoint) -> Bool {
        var point = origin
        guard let value = AXValueCreate(.cgPoint, &point) else { return false }
        return AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value) == .success
    }
}
